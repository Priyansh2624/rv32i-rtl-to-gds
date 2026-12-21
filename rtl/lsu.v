`timescale 1ns / 1ps

module lsu(
    input  wire [31:0] store_data,
    input  wire [31:0] mem_rdata,
    input  wire [2:0]  funct3,
    input  wire [1:0]  addr_lsb,
    input  wire        mem_write,

    output reg [31:0] mem_wdata,
    output reg [3:0]  wstrb,
    output reg [31:0] load_data
);

reg [7:0] selected_byte;
reg [15:0] selected_half;

always @(*) begin

    // Safe defaults
    mem_wdata     = 32'b0;
    wstrb         = 4'b0000;
    load_data     = 32'b0;
    selected_byte = 8'b0;
    selected_half = 16'b0;

    // =====================================================
    // STORE SIDE
    // =====================================================

    if (mem_write) begin

        case (funct3)

            // SB
            3'b000: begin

                case (addr_lsb)

                    2'b00: begin
                        mem_wdata = {24'b0, store_data[7:0]};
                        wstrb     = 4'b0001;
                    end

                    2'b01: begin
                        mem_wdata = {16'b0, store_data[7:0], 8'b0};
                        wstrb     = 4'b0010;
                    end

                    2'b10: begin
                        mem_wdata = {8'b0, store_data[7:0], 16'b0};
                        wstrb     = 4'b0100;
                    end

                    2'b11: begin
                        mem_wdata = {store_data[7:0], 24'b0};
                        wstrb     = 4'b1000;
                    end

                    default: begin
                        mem_wdata = 32'b0;
                        wstrb     = 4'b0000;
                    end

                endcase
            end

            // SH
            3'b001: begin

                if (addr_lsb[1] == 1'b0) begin
                    mem_wdata = {16'b0, store_data[15:0]};
                    wstrb     = 4'b0011;
                end
                else begin
                    mem_wdata = {store_data[15:0], 16'b0};
                    wstrb     = 4'b1100;
                end

            end

            // SW
            3'b010: begin
                mem_wdata = store_data;
                wstrb     = 4'b1111;
            end

            default: begin
                mem_wdata = 32'b0;
                wstrb     = 4'b0000;
            end

        endcase

    end

    // =====================================================
    // LOAD SIDE
    // =====================================================

    case (addr_lsb)

        2'b00: begin
            selected_byte = mem_rdata[7:0];
        end

        2'b01: begin
            selected_byte = mem_rdata[15:8];
        end

        2'b10: begin
            selected_byte = mem_rdata[23:16];
        end

        2'b11: begin
            selected_byte = mem_rdata[31:24];
        end

    endcase


    if (addr_lsb[1] == 1'b0)
        selected_half = mem_rdata[15:0];
    else
        selected_half = mem_rdata[31:16];


    case (funct3)

        // LB
        3'b000: begin
            load_data = {{24{selected_byte[7]}}, selected_byte};
        end

        // LH
        3'b001: begin
            load_data = {{16{selected_half[15]}}, selected_half};
        end

        // LW
        3'b010: begin
            load_data = mem_rdata;
        end

        // LBU
        3'b100: begin
            load_data = {24'b0, selected_byte};
        end

        // LHU
        3'b101: begin
            load_data = {16'b0, selected_half};
        end

        default: begin
            load_data = 32'b0;
        end

    endcase

end

endmodule
