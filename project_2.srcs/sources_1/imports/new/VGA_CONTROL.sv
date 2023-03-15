`timescale 1ns/1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 02/28/2023 06:09:56 PM
// Design Name: 
// Module Name: VGA_CONTROL
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

package MMIOPKG;
    typedef enum logic [31:0] {

        MMIO_REG_PAL_BG1_0 = 32'h2100_0000,
        MMIO_REG_PAL_BG1_1 = 32'h2100_0004,
        MMIO_REG_PAL_BG1_2 = 32'h2100_0008,
        MMIO_REG_PAL_BG1_3 = 32'h2100_000C,
        MMIO_REG_PAL_BG2_0 = 32'h2100_0010,
        MMIO_REG_PAL_BG2_1 = 32'h2100_0014,
        MMIO_REG_PAL_BG2_2 = 32'h2100_0018,
        MMIO_REG_PAL_BG2_3 = 32'h2100_001C,
        MMIO_REG_PAL_SP1_0 = 32'h2100_0020,
        MMIO_REG_PAL_SP1_1 = 32'h2100_0024,
        MMIO_REG_PAL_SP1_2 = 32'h2100_0028,
        MMIO_REG_PAL_SP1_3 = 32'h2100_002C,
        MMIO_REG_PAL_SP2_0 = 32'h2100_0030,
        MMIO_REG_PAL_SP2_1 = 32'h2100_0034,
        MMIO_REG_PAL_SP2_2 = 32'h2100_0038,
        MMIO_REG_PAL_SP2_3 = 32'h2100_003C,
        MMIO_PPU_VRAM_WRITABLE = 32'h2100_0040
    }MMIO_LOCATIONS_t;
    typedef enum logic [31:0] {
        MMIO_PPU_VRAM_START = 32'h2200_0000,
        MMIO_PPU_VRAM_END = 32'h2200_0840,
        MMIO_PPU_REG_START = 32'h2100_0000,
        MMIO_PPU_REG_END = 32'h2100_0040
    }MMIO_CONSTRAINTS_t;
endpackage: MMIOPKG

module PictureProccessingUnit(
    input reg clk_100Mhz,
    input reg reset,
    input logic mmio_write_enable,
    input logic[31:0] mmio_address,
    input logic[31:0] mmio_din,
    output logic[31:0] mmio_dout,
    //input logic [5:0]switches,
    output logic mmio_writable,
    output logic hsynch,
    output logic vsynch,
    output logic[11:0] rgb
);
    import MMIOPKG::*;

    logic[9:0] x_init, yshift;
    logic[9:0] x, x_prev, y, xshift;
    reg[1:0] clk_diver;
    reg[2:0] clk_diver125;
    // x shift is assigned given the x_init (which is the hsynch value or the actual pixel location at present on the screen)
    // the first 80 pixels are not assigned for. this makes the center of the 640 x 480 screen actually become a
    // 480 x 480 chunk that is displayed.
    assign xshift = (x_init < 80) ? 0:x_init-80;
    // the x value inside of the screen space. this will span from 0 -> 255
    // this happens by mapping the xshift values across for both the x and y
    // therefore transforming it from 480 -> 255
    assign x = (xshift >> 1);
    assign y = (yshift >> 1);

    logic [31:0] vram[0:528];

    initial begin
        $readmemh("sprite_test_4.mem", vram);
    end

    // enum for the offsets used in the vram
    // this is used for increased readability in the parts that access memory
    typedef enum logic [15:0] {
        // the "screen", or the memory where the tile id and pallet are stored in order
        VRAM_OFFSET_TILES = 0,
        // the offset to the memory where the tiles (color data) are stored!
        VRAM_OFFSET_TILE_ID = 256,
        VRAM_OFFSET_SPRITES = 256+256,
        VRAM_MAX_ADDR = 256+256+16-1,
        // the scalar for the tile id, because there are 4 addresses per tile
        VRAM_SCALAR_TILE_ID = 4
    } vram_enum_t;
    // VRAM RELATIVE STUFF
    // localparam VRAM_OFFSET_TILES = 0;
    // localparam VRAM_OFFSET_TILE_ID = 256;
    // localparam VRAM_OFFSET_SPRITES = 256+256;
    // localparam VRAM_MAX_ADDR = 256+256+16-1;

    // localparam VRAM_SCALAR_TILE_ID = 4;

    reg[11:0] control2out_rgb;
    wire video_on;

    // mmio adresable registers
    reg[47:0] reg_pal_bg1; // the first background pallet
    reg[47:0] reg_pal_bg2; // the second background pallet
    reg[47:0] reg_pal_sp1; // the first sprite pallet
    reg[47:0] reg_pal_sp2; // the second sprite pallet

    // enum for the pallets
    // used for the pallet id
    typedef enum logic [1:0] {
        PAL_BG1 = 2'b00, // background 1
        PAL_BG2 = 2'b01, // background 2
        PAL_SP1 = 2'b10, // sprite 1
        PAL_SP2 = 2'b11 // sprite 2
    } pal_id_t;

    // localparam PAL_BG1 = 2'b00; // background 1
    // localparam PAL_BG2 = 2'b01; // background 2
    // localparam PAL_SP1 = 2'b10; // sprite 1
    // localparam PAL_SP2 = 2'b11; // sprite 2

    // Pixel Queue (PQ) this code is what the pixels are actually written to the screen from
    //  there are 256 super pixels to be written to the screen
    // each super pixel has 2 bits for color id, and 2 bits for pallet id
    // therefore its size is 256*4 = 1024
    reg [1023:0] pq_data; // {256'{color, palet}}
    reg [1023:0] pq_tile_data;
    reg [1023:0] pq_sprite_data;
    reg [1023:0] pq_mask_data;
    reg[1:0] pq_color_id; // 2 bits for the current color value
    reg[1:0] pq_pallet_id; // 2 btis for the current pallet id
    wire[47:0] pq_pallet_out; // 48(12*4) bits for pallet out
    wire[11:0] pq_pixel_out; // 12 bits for pixel out

    // filling the current color and pallet from the queue
//    assign pq_color_id = pq_data[1021:1020];
//    assign pq_pallet_id = pq_data[1023:1022];
    assign {pq_pallet_id,pq_color_id} = pq_data[1023:1020];

    // assigning the pallets based on the pallet outs;
    assign pq_pallet_out = (pq_pallet_id == PAL_BG1) ? reg_pal_bg1:
        (pq_pallet_id == PAL_BG2) ? reg_pal_bg2:
            (pq_pallet_id == PAL_SP1) ? reg_pal_sp1:
                (pq_pallet_id == PAL_SP2) ? reg_pal_sp2:48'b0;

    // assigning the color based ont the color from the pallet out!
    assign pq_pixel_out = (pq_color_id == 2'b00) ? pq_pallet_out[47:36]:
        (pq_color_id == 2'b01) ? pq_pallet_out[35:24]:
            (pq_color_id == 2'b10) ? pq_pallet_out[23:12]:
                (pq_color_id == 2'b11) ? pq_pallet_out[11:0]:12'h0;


    //////////////////////////////////// RENDERING ////////////////////////////////////
    // the rendering sequence is broken into 3 segments
    // 1 - prerender blank (first 80 pixels of horizontal )
    // 2 - render fill     ( next 480 pixels of horizontal )
    // 3 - postrender blank (last 240 pixels of horizontal)
    //
    // in this simnple implementation the only time things will be compued is in the pre render blank
    // this will be broken into a few different state machines
    // the first is to fill the pixel queue with the tiles
    // the second is the fill the pixel queu with any possible sprites
    /////////////////////////////////////////////////////////////////////////////////


    // tile to pq fsm

    /////////////////////////////////////////////////////////////////////////////
    // TILE PRIO QUEUE
    /////////////////////////////////////////////////////////////////////////////

    typedef enum {TILE_PQ_READ_TILE_ID, TILE_PQ_LOAD_TILE, TILE_PQ_WRITE2TILE_PQ, TILE_PQ_AWAIT} TILE_PQ_FSM_STATES;
    TILE_PQ_FSM_STATES TILE_PQ_FSM_PS;
    TILE_PQ_FSM_STATES TILE_PQ_FSM_NS;

    reg[5:0] tile_pq_tile_id;
    reg[1:0] tile_pq_tile_pal;
    reg[15:0] tile_pq_read_present;
    reg[9:0] tile_pq_x_count;

    reg tile2sprite_enable;
    reg sprite2tile_done;
    reg temp_test;

    always_ff @ (posedge clk_100Mhz) begin
        if (reset) begin
            tile_pq_read_present <= 0;
            tile_pq_tile_id <= 0;
            tile_pq_tile_pal <= 0;
            tile_pq_x_count <= 0;
            tile2sprite_enable <= 1'b0; // disable sprites


            TILE_PQ_FSM_NS <= TILE_PQ_AWAIT;
        end else begin
            TILE_PQ_FSM_PS <= TILE_PQ_FSM_NS;
            case (TILE_PQ_FSM_PS)
                TILE_PQ_READ_TILE_ID: begin
                    if (tile_pq_x_count < 256) begin
                        tile2sprite_enable <= 1'b0; // disable sprites
                        // x -> 4 tiles per addr -> 32 per horizontal -> 8 addr per horizontal
                        // 255 (max for x) -> 8 bits -> top 8 values of x determine which memory address!
                        // 256 -> 8 bits. 10 given -> 9 (bits actually 7)->5 determines the memory adress needed
                        {tile_pq_tile_id, tile_pq_tile_pal} <= (tile_pq_x_count[4:3] == 2'b00) ? vram[VRAM_OFFSET_TILES+tile_pq_x_count[9:5]+{y[9:3], 3'b000}][31:24]:
                                                               (tile_pq_x_count[4:3] == 2'b01) ? vram[VRAM_OFFSET_TILES+tile_pq_x_count[9:5]+{y[9:3], 3'b000}][23:16]:
                                                               (tile_pq_x_count[4:3] == 2'b10) ? vram[VRAM_OFFSET_TILES+tile_pq_x_count[9:5]+{y[9:3], 3'b000}][15:8]:
                                                                                                 vram[VRAM_OFFSET_TILES+tile_pq_x_count[9:5]+{y[9:3], 3'b000}][7:0];
                        TILE_PQ_FSM_NS <= TILE_PQ_LOAD_TILE;
                    end else begin
                        tile2sprite_enable <= 1'b1; // enable sprite rendering
                        TILE_PQ_FSM_NS <= TILE_PQ_AWAIT; // go to await when it is done loading in the tiles to the pq
                    end
                end
                TILE_PQ_LOAD_TILE: begin
                    // reads out the color id's for the current tile
                    tile_pq_read_present <= (y[0] == 1'b0) ? vram[VRAM_OFFSET_TILE_ID+(VRAM_SCALAR_TILE_ID*tile_pq_tile_id)+y[2:1]][31:16]:
                        vram[VRAM_OFFSET_TILE_ID+(VRAM_SCALAR_TILE_ID*tile_pq_tile_id)+y[2:1]][15:0];
                    TILE_PQ_FSM_NS <= TILE_PQ_WRITE2TILE_PQ;
                end
                TILE_PQ_WRITE2TILE_PQ: begin
                    // pq data is stored pallet then color... we're going to have 8 of these
                    pq_tile_data <= {pq_tile_data[1023-32:0], tile_pq_tile_pal, tile_pq_read_present[15:14],
                        tile_pq_tile_pal, tile_pq_read_present[13:12],
                        tile_pq_tile_pal, tile_pq_read_present[11:10],
                        tile_pq_tile_pal, tile_pq_read_present[9:8],
                        tile_pq_tile_pal, tile_pq_read_present[7:6],
                        tile_pq_tile_pal, tile_pq_read_present[5:4],
                        tile_pq_tile_pal, tile_pq_read_present[3:2],
                        tile_pq_tile_pal, tile_pq_read_present[1:0]
                        };
                    tile_pq_x_count <= tile_pq_x_count+8;
                    TILE_PQ_FSM_NS <= TILE_PQ_READ_TILE_ID;
                end
                TILE_PQ_AWAIT: begin
                    if (x_init == 0) begin
                        TILE_PQ_FSM_NS <= TILE_PQ_READ_TILE_ID;
                        tile_pq_x_count <= 0;
                        pq_tile_data <= 0;
                    end
                    else begin
                        TILE_PQ_FSM_NS <= TILE_PQ_AWAIT;
                    end
                    if ( (x_init >=80) ||  (sprite2tile_done == 1'b1)) begin
                        tile2sprite_enable <=0;
                    end
                end
                default: begin TILE_PQ_FSM_NS <= TILE_PQ_AWAIT; end
            endcase
            
            
            
            if (video_on == 1'b1) begin
                if((x_prev + 1) == x) begin
                        pq_data <= {pq_data[1023-4:0], 4'b0};
                end
                if((x_prev + 2) == x) begin
                        pq_data <= {pq_data[1023-8:0], 8'h0};
                end
            end else begin
                pq_data <= (pq_tile_data & ~pq_mask_data) | (pq_mask_data & pq_sprite_data);
            end
        end
    end

    /////////////////////////////////////////////////////////////////////////////
    // SPRITE PRIORITY QUEUE
    /////////////////////////////////////////////////////////////////////////////

    typedef enum {SPRITE_PQ_AWAIT,SPRITE_PQ_LOAD,SPRITE_PQ_VALID, SPRITE_PQ_LOAD_TILE,SPRITE_PQ_BUFFER_SET,SPRITE_PQ_WRITE2SPRITE_PQ} SPRITE_PQ_FSM_STATES;
    SPRITE_PQ_FSM_STATES SPRITE_PQ_FSM_PS;
    SPRITE_PQ_FSM_STATES SPRITE_PQ_FSM_NS;
    // sprites

    logic signed [9:0] x_clamp,x_clamp_8;
    logic signed [9:0] y_clamp,y_clamp_8;
    reg [31:0] sprite;
    reg [5:0] sprite_pq_tile_id;
    reg [15:0]sprite_tile_data;
    reg [31:0] sprite_tile_buffer;
    reg [31:0] sprite_mask_buffer;

    // the set number of sprites is 16. using 256 for future use of back porch and h blank
    logic [7:0] cur_sprite_index;

    always_ff @(posedge clk_100Mhz) begin
       if(reset) begin
           SPRITE_PQ_FSM_NS <= SPRITE_PQ_AWAIT;
           cur_sprite_index <= 0;
           sprite <= 0;
           y_clamp <= 0; y_clamp_8 <= 0;
           x_clamp <= 0; x_clamp_8 <= 0;
           sprite_tile_data <= 0;
           sprite_tile_buffer<=0;
           sprite_mask_buffer<=0;
           sprite_pq_tile_id <= 0;
           pq_mask_data <= 0;
           pq_sprite_data <= 0;
       end else begin
           SPRITE_PQ_FSM_PS <= SPRITE_PQ_FSM_NS;
           case(SPRITE_PQ_FSM_PS)
               SPRITE_PQ_AWAIT: begin
                    if (( x_init < 80) && (tile2sprite_enable == 1'b1)) begin
                        cur_sprite_index <= 0;
                        sprite_tile_buffer <= 0;
                        sprite_mask_buffer <= 0;
                        pq_sprite_data <= 0;
                        pq_mask_data <= 0;
                        SPRITE_PQ_FSM_NS <= SPRITE_PQ_LOAD;
                    end else begin
                        SPRITE_PQ_FSM_NS <= SPRITE_PQ_AWAIT;
                    end
                end
                SPRITE_PQ_LOAD: begin
                    if (cur_sprite_index < 16) begin
                        sprite <= vram[VRAM_OFFSET_SPRITES + cur_sprite_index];
                        SPRITE_PQ_FSM_NS <= SPRITE_PQ_VALID;
                        sprite2tile_done <= 1'b0;
                    end else begin
                        cur_sprite_index <= 0;
                        sprite2tile_done <= 1'b1;
                        SPRITE_PQ_FSM_NS <= SPRITE_PQ_AWAIT;
                    end
                end
               SPRITE_PQ_VALID: begin
                    if (($signed(sprite[22:14]) <= y) && (($signed(sprite[22:14]+ 8) ) > y)) begin
                        // sprite is valid
                        // clamp the values to make life nice
                        y_clamp = ($signed(sprite[22:14]) >= 0) ? $signed(sprite[22:14]) : 0;
                        y_clamp_8 = ($signed(sprite[22:14] + 8)  <= 0) ? 0 :
                                    (($signed(sprite[22:14] + 8) ) >= 255) ? 255 : $signed(sprite[22:14] + 8);
                        x_clamp = ($signed(sprite[31:23]) >= 0) ? $signed(sprite[31:23]) : 0;
                        x_clamp_8 = ($signed(sprite[31:23]+ 8)  <= 0) ? 0 :
                            (($signed(sprite[31:23] + 8) ) >= 255) ? 255 : $signed(sprite[31:23] + 8);
                        
                        // load this sprite to screen?
                        SPRITE_PQ_FSM_NS <=SPRITE_PQ_LOAD_TILE;
                            sprite_pq_tile_id <= sprite[7:2];
                    end else begin
                        // sprite is not valid
                        // goto next sprite
                        cur_sprite_index <= cur_sprite_index + 1;
                        SPRITE_PQ_FSM_NS <= SPRITE_PQ_LOAD;
                        pq_sprite_data <= 0;
                        pq_mask_data <= 0;
                    end
                end
               SPRITE_PQ_LOAD_TILE: begin

                   // load in the sprite tile data
                   // this is done by going to the ram where the tiles are stored.
                   // each tile takes up 4 memory addresses => VRAM_SCALAR_TILE_ID = 4default :
                   // then adding the y value to get the proper line of memory needed. and then splitting by the parity of the height
                   // the parity of the height determines if it is the front or the back of the address where the current line of the tile is held
                   // this happens since each horizontal strip is held in 16 bits (8*2 bits) since 2 bits is the size of the color determination
                   sprite_tile_data <= (((y-y_clamp) & 1) == 0) ? vram[VRAM_OFFSET_TILE_ID+(VRAM_SCALAR_TILE_ID*sprite_pq_tile_id)+((y-y_clamp)>>1)][31:16]:
                                                              vram[VRAM_OFFSET_TILE_ID+(VRAM_SCALAR_TILE_ID*sprite_pq_tile_id)+((y-y_clamp-1)>>1)][15:0];
                                                              SPRITE_PQ_FSM_NS <= SPRITE_PQ_BUFFER_SET;
                   if ((y-y_clamp) == 8)
                   begin 
                    $display("POOP");
                   end
                
               end
               SPRITE_PQ_BUFFER_SET: begin

                    // create the data for the sprites. this state technically does not need to exist as it could be slotted in with the next state
                    // however for readibility I have included it
                   sprite_tile_buffer <= {sprite[1:0], sprite_tile_data[15:14],
                       sprite[1:0], sprite_tile_data[13:12],
                       sprite[1:0], sprite_tile_data[11:10],
                       sprite[1:0], sprite_tile_data[9:8],
                       sprite[1:0], sprite_tile_data[7:6],
                       sprite[1:0], sprite_tile_data[5:4],
                       sprite[1:0], sprite_tile_data[3:2],
                       sprite[1:0], sprite_tile_data[1:0]
                       };
                   sprite_mask_buffer <= {(sprite_tile_data[15:14] == 2'b00) ? 4'b0000 : 4'b1111,
                       (sprite_tile_data[13:12] == 2'b00) ? 4'b0000 : 4'b1111,
                       (sprite_tile_data[11:10] == 2'b00) ? 4'b0000 : 4'b1111,
                       (sprite_tile_data[9:8] == 2'b00) ? 4'b0000 : 4'b1111,
                       (sprite_tile_data[7:6] == 2'b00) ? 4'b0000 : 4'b1111,
                       (sprite_tile_data[5:4] == 2'b00) ? 4'b0000 : 4'b1111,
                       (sprite_tile_data[3:2] == 2'b00) ? 4'b0000 : 4'b1111,
                       (sprite_tile_data[1:0] == 2'b00) ? 4'b0000 : 4'b1111
                       };

                   // goto the next sprite!
                   cur_sprite_index <= cur_sprite_index + 1;
                   SPRITE_PQ_FSM_NS <= SPRITE_PQ_WRITE2SPRITE_PQ;
               end
               SPRITE_PQ_WRITE2SPRITE_PQ: begin
                   // almost the same operation that is done to make the pq_data from the sprite data.
                   // makes the sprite data update where there is a sprite, in all other places do nothing!
                   pq_sprite_data <= (pq_sprite_data & ~(({sprite_mask_buffer,992'h0} << ($signed((x_clamp - x_clamp_8)+8)*4))>>(x_clamp*4))) | ((({sprite_tile_buffer,992'h0} << ($signed((x_clamp - x_clamp_8)+8)*4))>>(x_clamp*4)) & (({sprite_mask_buffer,992'h0} << ($signed((x_clamp - x_clamp_8)+8)*4))>>(x_clamp*4)));
                   pq_mask_data <= (pq_mask_data | (({sprite_mask_buffer,992'h0} << ($signed((x_clamp - x_clamp_8)+8)*4))>>(x_clamp*4)));
                   // load the net sprite
                   cur_sprite_index <= cur_sprite_index + 1;
                   SPRITE_PQ_FSM_NS <= SPRITE_PQ_LOAD;
               end
               default : SPRITE_PQ_FSM_NS <= SPRITE_PQ_AWAIT;
           endcase
       end

    end


    /////////////////////////////////////////////////////////////////////////////
    // MMIO
    /////////////////////////////////////////////////////////////////////////////

    assign mmio_writable = (yshift > 480) || (video_on == 1'b0) && (x > 80);

    // writing to the screen data and the tile data and sprite data is done through the MMIO

    // can only write to the screen data when the screen is not being drawn
    // this is done to prevent the screen from being corrupted
    // therefore writing can only happen when video_on is low and x > 0

    always_ff @ (posedge clk_100Mhz) begin
        if(mmio_writable && (mmio_address <= MMIO_PPU_VRAM_END) && (mmio_address >= MMIO_PPU_VRAM_START)  && mmio_write_enable) begin
            vram[mmio_address] <= mmio_din;
        end
    end



    // register assignment via mmio
    // this is used for color assignment
    // this implements the above enum type
    // in addition it holds the default values for the colors
    always_ff @(posedge clk_100Mhz, posedge reset) begin
        if (reset) begin
            reg_pal_bg1 <= 48'hFFF_DEA_000_000;
            reg_pal_bg2 <= 48'h000_F00_00F_FF0;
            reg_pal_sp1 <= 48'h000_F50_050_0af;
            reg_pal_sp2 <= 48'h000_0A0_0F0_F0F;
        end else begin
            if (mmio_writable) begin
                case (mmio_address)
                    MMIO_REG_PAL_BG1_0: reg_pal_bg1[47:36] <= mmio_din[11:0];
                    MMIO_REG_PAL_BG1_1: reg_pal_bg1[35:24] <= mmio_din[11:0];
                    MMIO_REG_PAL_BG1_2: reg_pal_bg1[23:12] <= mmio_din[11:0];
                    MMIO_REG_PAL_BG1_3: reg_pal_bg1[11:0] <= mmio_din[11:0];
                    MMIO_REG_PAL_BG2_0: reg_pal_bg2[47:36] <= mmio_din[11:0];
                    MMIO_REG_PAL_BG2_1: reg_pal_bg2[35:24] <= mmio_din[11:0];
                    MMIO_REG_PAL_BG2_2: reg_pal_bg2[23:12] <= mmio_din[11:0];
                    MMIO_REG_PAL_BG2_3: reg_pal_bg2[11:0] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP1_0: reg_pal_sp1[47:36] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP1_1: reg_pal_sp1[35:24] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP1_2: reg_pal_sp1[23:12] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP1_3: reg_pal_sp1[11:0] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP2_0: reg_pal_sp2[47:36] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP2_1: reg_pal_sp2[35:24] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP2_2: reg_pal_sp2[23:12] <= mmio_din[11:0];
                    MMIO_REG_PAL_SP2_3: reg_pal_sp2[11:0] <= mmio_din[11:0];
                    default : begin end
                endcase
            end
        end
    end

    // reading from the registers and from the vram
    always_comb begin
        mmio_dout <= 32'hFFFF_FFFF;
        if(mmio_address[31:24] == 8'h21) begin
            case (mmio_address)
                MMIO_REG_PAL_BG1_0: mmio_dout <= {20'h0,reg_pal_bg1[47:36]};
                MMIO_REG_PAL_BG1_1: mmio_dout <= {20'h0,reg_pal_bg1[35:24]};
                MMIO_REG_PAL_BG1_2: mmio_dout <= {20'h0,reg_pal_bg1[23:12]};
                MMIO_REG_PAL_BG1_3: mmio_dout <= {20'h0,reg_pal_bg1[11:0]};
                MMIO_REG_PAL_BG2_0: mmio_dout <= {20'h0,reg_pal_bg2[47:36]};
                MMIO_REG_PAL_BG2_1: mmio_dout <= {20'h0,reg_pal_bg2[35:24]};
                MMIO_REG_PAL_BG2_2: mmio_dout <= {20'h0,reg_pal_bg2[23:12]};
                MMIO_REG_PAL_BG2_3: mmio_dout <= {20'h0,reg_pal_bg2[11:0]};
                MMIO_REG_PAL_SP1_0: mmio_dout <= {20'h0,reg_pal_sp1[47:36]};
                MMIO_REG_PAL_SP1_1: mmio_dout <= {20'h0,reg_pal_sp1[35:24]};
                MMIO_REG_PAL_SP1_2: mmio_dout <= {20'h0,reg_pal_sp1[23:12]};
                MMIO_REG_PAL_SP1_3: mmio_dout <= {20'h0,reg_pal_sp1[11:0]};
                MMIO_REG_PAL_SP2_0: mmio_dout <= {20'h0,reg_pal_sp2[47:36]};
                MMIO_REG_PAL_SP2_1: mmio_dout <= {20'h0,reg_pal_sp2[35:24]};
                MMIO_REG_PAL_SP2_2: mmio_dout <= {20'h0,reg_pal_sp2[23:12]};
                MMIO_REG_PAL_SP2_3: mmio_dout <= {20'h0,reg_pal_sp2[11:0]};
                default : mmio_dout <= 32'hFFFF_FFFF;
            endcase
        end else if(mmio_address[31:24]==8'h22) begin
            if(mmio_address <= VRAM_MAX_ADDR) begin
                mmio_dout <= vram[mmio_address];
            end else begin
                mmio_dout <= 32'hFFFF_FFFF;
            end
        end else begin
            mmio_dout <= 32'hFFFF_FFFF;
        end
    end

    /////////////////////////////////////////////////////////////////////////////
    //  OUTPUT COLOR ASSIGNMENT
    /////////////////////////////////////////////////////////////////////////////

    // true screen rendering
    // takes the pixel queue and assigns it to the output var, which then gets updated to rgb
    always_ff @(posedge clk_100Mhz or posedge reset) begin
        x_prev <= x;
        if (reset) begin
            control2out_rgb <= 12'b0;
        end else begin
            if ((x_init >= 80) && (x >= 0) && video_on) begin
                control2out_rgb <= pq_pixel_out;
            end
        end
    end

    // video on and video off comb
    always_comb begin
        if (reset) begin
            rgb = 12'b0;
        end else begin
            if (video_on) begin
                rgb = control2out_rgb;
            end else begin
                rgb = 12'b0;
            end

        end
    end
    /////////////////////////////////////////////////////////////////////////////
    // SUBMODULES
    /////////////////////////////////////////////////////////////////////////////

    VGA_CONTROL vga_control(
        .clk_100Mhz(clk_100Mhz),
        .reset(reset),
        .video_on(video_on),
        .hsynch_cur(hsynch), // output hsynch
        .vsynch_cur(vsynch), // output vsynch
        .vga_clk_25Mhz(), // output clk
        .clk_diver(clk_diver),
        .hcount_cur(x_init), // output x pos
        .vcount_cur(yshift) // output y pos
    );

endmodule


module VGA_CONTROL(
    input logic clk_100Mhz,
    input logic reset,
    output logic video_on,
    output logic hsynch_cur,
    output logic vsynch_cur,
    output logic vga_clk_25Mhz,
    output reg[1:0] clk_diver,
    output logic[9:0] hcount_cur,
    output logic[9:0] vcount_cur
);


    parameter HD = 640;             // horizontal display area width in pixels
    parameter HF = 48;              // horizontal front porch width in pixels
    parameter HB = 16;              // horizontal back porch width in pixels
    parameter HR = 96;              // horizontal retrace width in pixels
    parameter HMAX = HD+HF+HB+HR-1; // max value of horizontal counter = 799
    // Total vertical length of screen = 525 pixels, partitioned into sections
    parameter VD = 480;             // vertical display area length in pixels 
    parameter VF = 10;              // vertical front porch length in pixels  
    parameter VB = 33;              // vertical back porch length in pixels   
    parameter VR = 2;               // vertical retrace length in pixels  
    parameter VMAX = VD+VF+VB+VR-1; // max value of vertical counter = 524   

    // generate 25Mhz clk


    always_ff @(posedge clk_100Mhz or posedge reset) begin
        if (reset) begin
            clk_diver <= 2'b0;
        end else begin
            clk_diver <= clk_diver+1;
        end
    end

    assign vga_clk_25Mhz = (clk_diver == 2'b0) ? 1'b1:1'b0;

    logic[9:0] hcount_next;
    logic[9:0] vcount_next;

    logic vsynch_next, hsynch_next;

    always_ff @(posedge clk_100Mhz or posedge reset) begin
        if (clk_diver == 2'b10) begin
            if (reset) begin
                hcount_next <= 0;
                vcount_next <= 0;
            end else begin
                vcount_next <= (hcount_cur == HMAX) ?
                    (vcount_cur == VMAX) ?
                        0:vcount_cur+1
                    :vcount_cur;
                hcount_next <= (hcount_cur == HMAX) ? 0:hcount_cur+1;
            end
        end


        if (reset) begin
            hcount_cur <= 0;
            vcount_cur <= 0;
            vsynch_cur <= 0;
            hsynch_cur <= 0;
        end
        else if ((clk_diver == 2'b11)) begin
            hcount_cur <= hcount_next;
            vcount_cur <= vcount_next;
            vsynch_cur <= vsynch_next;
            hsynch_cur <= hsynch_next;
        end

    end


    assign hsynch_next = (hcount_cur >= (HD+HB) && hcount_cur <= (HD+HB+HR-1));

    // v_sync_next asserted within the vertical retrace area
    assign vsynch_next = (vcount_cur >= (VD+VB) && vcount_cur <= (VD+VB+VR-1));

    // Video ON/OFF - only ON while pixel counts are within the display area
    assign video_on = (hcount_cur < HD-80) && (hcount_cur >= 80) && (vcount_cur < VD); // 0-639 and 0-479 

endmodule

