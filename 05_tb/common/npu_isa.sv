`timescale 1ns/1ps

package npu_isa_pkg;
    typedef enum logic [3:0] {
        IDLE,
        IF_REQ,
        IF_CAPTURE,
        ID,
        EX,
        MEM_START,
        MEM_WAIT,
        WB,
        HALTED
    } ic_state_t;

    typedef enum logic [3:0] {
        A_ADD,
        A_AND,
        A_OR,
        A_SLL,
        A_SRL,
        A_LUI
    } alu_t;

    typedef enum logic [1:0] {
        B_NONE,
        B_EQ,
        B_NE,
        B_JAL
    } branch_t;

    typedef enum logic [1:0] {
        M_NONE,
        M_LW,
        M_SW
    } mem_t;

    typedef enum logic [2:0] {
        N_NONE,
        N_LOAD,
        N_STORE,
        N_GEMM,
        N_ARG
    } npu_t;

    typedef enum logic [1:0] {
        C_NONE,
        C_READ,
        C_WRITE,
        C_SET
    } csr_t;

    typedef enum logic [1:0] {
        S_NONE,
        S_START,
        S_STOP,
        S_END
    } sys_t;

    typedef struct packed {
        alu_t       alu_op;
        logic       alu_src_a;
        logic       alu_src_b;
        branch_t    branch_op;
        mem_t       mem_op;
        csr_t       csr_op;
        npu_t       npu_op;
        sys_t       sys_op;
        logic       reg_write;
        logic [2:0] wb_sel;
    } control_t;

    typedef struct packed {
        logic [31:0] pc;
        logic [31:0] rs1_data;
        logic [31:0] rs2_data;
        logic [31:0] rs3_data;
        logic [31:0] imm;
        logic [2:0]  rd;
        logic [11:0] csr_addr;
        control_t    c;
    } id_ex_t;

    typedef struct packed {
        logic [31:0] result;
        logic [31:0] pc_next;
        logic [2:0]  rd;
        logic        reg_write;
        logic [2:0]  wb_sel;
        mem_t        mem_op;
        npu_t        npu_op;
        csr_t        csr_op;
        logic [11:0] csr_addr;
        logic [31:0] csr_wdata;
        sys_t        sys_op;
        logic [31:0] src;
        logic [31:0] dst;
        logic [31:0] len;
    } ex_mem_t;

    typedef struct packed {
        logic [31:0] result;
        logic [31:0] pc_next;
        logic [2:0]  rd;
        logic        reg_write;
    } mem_wb_t;
endpackage

module instruction_decoder (
    input  logic [31:0]          instr,
    output npu_isa_pkg::control_t c,
    output logic [31:0]          imm,
    output logic [11:0]          csr_addr
);

import npu_isa_pkg::*;

always_comb begin
    c        = '0;
    c.alu_op = A_ADD;
    imm      = {{20{instr[31]}}, instr[31:20]};
    csr_addr = instr[31:20];

    case (instr[6:0])
        7'h37: begin
            c.alu_op    = A_LUI;
            c.alu_src_b = 1'b1;
            c.reg_write = 1'b1;
            imm         = {instr[31:12], 12'd0};
        end

        7'h33: begin
            c.reg_write = 1'b1;
            case (instr[14:12])
                3'd7:    c.alu_op = A_AND;
                3'd6:    c.alu_op = A_OR;
                default: c.alu_op = A_ADD;
            endcase
        end

        7'h13: begin
            c.reg_write = 1'b1;
            c.alu_src_b = 1'b1;
            case (instr[14:12])
                3'd7:    c.alu_op = A_AND;
                3'd6:    c.alu_op = A_OR;
                3'd1:    c.alu_op = A_SLL;
                3'd5:    c.alu_op = A_SRL;
                default: c.alu_op = A_ADD;
            endcase
        end

        7'h63: begin
            c.branch_op = (instr[14:12] == 3'd0) ? B_EQ : B_NE;
            imm         = {{19{instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
        end

        7'h6f: begin
            c.branch_op = B_JAL;
            c.reg_write = 1'b1;
            c.wb_sel    = 3'd1;
            imm         = {{11{instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
        end

        7'h03: begin
            c.mem_op    = M_LW;
            c.alu_src_b = 1'b1;
            c.reg_write = 1'b1;
            c.wb_sel    = 3'd3;
        end

        7'h23: begin
            c.mem_op    = M_SW;
            c.alu_src_b = 1'b1;
            imm         = {{20{instr[31]}}, instr[31:25], instr[11:7]};
        end

        7'h73: begin
            if (instr[14:12] == 3'd1) begin
                c.csr_op = C_WRITE;
            end else begin
                c.csr_op    = C_READ;
                c.reg_write = 1'b1;
                c.wb_sel    = 3'd2;
            end
        end

        7'h0b: begin
            c.csr_op = C_SET;
            csr_addr = instr[18:7];
            imm      = {{19{instr[31]}}, instr[31:19]};
        end

        7'h2b: begin
            case (instr[14:12])
                3'd0: c.npu_op = N_LOAD;
                3'd1: c.npu_op = N_STORE;
                3'd2: begin
                    if (instr[31:25] == 7'd0) begin
                        c.npu_op = N_GEMM;
                    end else begin
                        c.npu_op    = N_ARG;
                        c.reg_write = 1'b1;
                        c.wb_sel    = 3'd3;
                    end
                end
                3'd3: begin
                    case (instr[31:25])
                        7'd0:    c.sys_op = S_START;
                        7'd1:    c.sys_op = S_STOP;
                        7'd2:    c.sys_op = S_END;
                        default: c.sys_op = S_NONE;
                    endcase
                end
                default: begin end
            endcase
        end

        default: begin end
    endcase
end

endmodule

module register_file (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        we,
    input  logic [2:0]  wa,
    input  logic [2:0]  ra,
    input  logic [2:0]  rb,
    input  logic [2:0]  rc,
    input  logic [31:0] wd,
    output logic [31:0] a,
    output logic [31:0] b,
    output logic [31:0] c
);

logic [31:0] r [1:7];

assign a = (ra == 3'd0) ? 32'd0 : r[ra];
assign b = (rb == 3'd0) ? 32'd0 : r[rb];
assign c = (rc == 3'd0) ? 32'd0 : r[rc];

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        for (int i = 1; i < 8; i = i + 1)
            r[i] <= 32'd0;
    end else if (we && (wa != 3'd0)) begin
        r[wa] <= wd;
    end
end

endmodule

module scalar_alu (
    input  logic [31:0]       a,
    input  logic [31:0]       b,
    input  npu_isa_pkg::alu_t op,
    output logic [31:0]       y
);

import npu_isa_pkg::*;

always_comb begin
    case (op)
        A_AND:   y = a & b;
        A_OR:    y = a | b;
        A_SLL:   y = a << b[4:0];
        A_SRL:   y = a >> b[4:0];
        A_LUI:   y = b;
        default: y = a + b;
    endcase
end

endmodule

module csr_file (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        we,
    input  logic [11:0] waddr,
    input  logic [11:0] raddr,
    input  logic [31:0] wdata,
    input  logic [31:0] count,
    input  logic        halted,
    input  logic        overflow,
    output logic [31:0] rdata,
    output logic [31:0] src0,
    output logic [31:0] src1,
    output logic [31:0] dst,
    output logic [31:0] bias,
    output logic [31:0] arg_src,
    output logic [20:0] dim,
    output logic [11:0] cfg,
    output logic [3:0]  arg_len
);

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        src0    <= 32'd0;
        src1    <= 32'd0;
        dst     <= 32'd0;
        bias    <= 32'd0;
        dim     <= 21'd0;
        cfg     <= 12'd0;
        arg_src <= 32'd0;
        arg_len <= 4'd0;
    end else if (we) begin
        case (waddr)
            12'h7c0: src0    <= wdata;
            12'h7c1: src1    <= wdata;
            12'h7c2: dst     <= wdata;
            12'h7c3: bias    <= wdata;
            12'h7c4: dim     <= wdata[20:0];
            12'h7c7: cfg     <= wdata[11:0];
            12'h7e0: arg_src <= wdata;
            12'h7e1: arg_len <= wdata[3:0];
            default: begin end
        endcase
    end
end

always_comb begin
    case (raddr)
        12'h7c0: rdata = src0;
        12'h7c1: rdata = src1;
        12'h7c2: rdata = dst;
        12'h7c3: rdata = bias;
        12'h7c4: rdata = {11'd0, dim};
        12'h7c7: rdata = {20'd0, cfg};
        12'h7e0: rdata = arg_src;
        12'h7e1: rdata = {28'd0, arg_len};
        12'h7f0: rdata = count;
        12'h7f2: rdata = {30'd0, overflow, halted};
        default: rdata = 32'd0;
    endcase
end

endmodule

module perf_timer (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        tstart,
    input  logic        tstop,
    input  logic        dma_active,
    input  logic        gemm_active,
    output logic [31:0] count,
    output logic        overflow
);

logic armed;

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        count    <= 32'd0;
        overflow <= 1'b0;
        armed    <= 1'b0;
    end else if (tstart) begin
        count    <= 32'd0;
        overflow <= 1'b0;
        armed    <= 1'b1;
    end else begin
        if (tstop)
            armed <= 1'b0;
        if (armed && (dma_active || gemm_active)) begin
            count <= count + 32'd1;
            if (&count)
                overflow <= 1'b1;
        end
    end
end

endmodule

module instruction_controller (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        start,
    output logic        busy,
    output logic        done,

    output logic        imem_en,
    output logic [31:0] imem_addr,
    input  logic [31:0] imem_rdata,

    output logic        scalar_en,
    output logic        scalar_we,
    output logic [31:0] scalar_addr,
    output logic [31:0] scalar_wdata,
    input  logic [31:0] dmem_rdata,

    output logic        dma_start,
    output logic        dma_store,
    output logic        gemm_start,
    output logic        arg_start,
    output logic [1:0]  owner,
    output logic [31:0] dma_src,
    output logic [31:0] dma_dst,
    output logic [31:0] dma_len,

    input  logic        dma_done,
    input  logic        gemm_done,
    input  logic        arg_done,
    input  logic        dma_active,
    input  logic        gemm_active,
    input  logic [3:0]  arg_result,

    output logic [31:0] src0,
    output logic [31:0] src1,
    output logic [31:0] dst,
    output logic [31:0] bias,
    output logic [31:0] arg_src,
    output logic [20:0] dim,
    output logic [11:0] cfg,
    output logic [3:0]  arg_len
);

import npu_isa_pkg::*;

ic_state_t   state;
logic [31:0] pc;
logic [31:0] if_id;
id_ex_t      id_ex;
ex_mem_t     ex_mem;
mem_wb_t     mem_wb;

control_t    decoded;
logic [31:0] immediate;
logic [31:0] r1;
logic [31:0] r2;
logic [31:0] r3;
logic [31:0] alu_y;
logic [31:0] csr_rdata;
logic [31:0] count;
logic [31:0] wb_data;
logic [11:0] csr_addr;
logic        overflow;
logic        awaited_done;
logic        use_mem_wb;
logic        rf_we;

instruction_decoder u_decode (
    .instr(if_id),
    .c(decoded),
    .imm(immediate),
    .csr_addr(csr_addr)
);

register_file u_gpr (
    .clk(clk),
    .rst_n(rst_n),
    .we(rf_we),
    .wa(use_mem_wb ? mem_wb.rd : ex_mem.rd),
    .ra(if_id[17:15]),
    .rb(if_id[22:20]),
    .rc(if_id[9:7]),
    .wd(wb_data),
    .a(r1),
    .b(r2),
    .c(r3)
);

scalar_alu u_alu (
    .a(id_ex.c.alu_src_a ? id_ex.pc : id_ex.rs1_data),
    .b(id_ex.c.alu_src_b ? id_ex.imm : id_ex.rs2_data),
    .op(id_ex.c.alu_op),
    .y(alu_y)
);

csr_file u_csr (
    .clk(clk),
    .rst_n(rst_n),
    .we((state == WB) && ((ex_mem.csr_op == C_WRITE) || (ex_mem.csr_op == C_SET))),
    .waddr(ex_mem.csr_addr),
    .raddr(id_ex.csr_addr),
    .wdata(ex_mem.csr_wdata),
    .count(count),
    .halted(state == HALTED),
    .overflow(overflow),
    .rdata(csr_rdata),
    .src0(src0),
    .src1(src1),
    .dst(dst),
    .bias(bias),
    .arg_src(arg_src),
    .dim(dim),
    .cfg(cfg),
    .arg_len(arg_len)
);

perf_timer u_timer (
    .clk(clk),
    .rst_n(rst_n),
    .tstart((state == WB) && (ex_mem.sys_op == S_START)),
    .tstop((state == WB) && (ex_mem.sys_op == S_STOP)),
    .dma_active(dma_active),
    .gemm_active(gemm_active),
    .count(count),
    .overflow(overflow)
);

assign busy         = (state != IDLE) && (state != HALTED);
assign imem_en      = (state == IF_REQ);
assign imem_addr    = pc;
assign use_mem_wb   = (ex_mem.mem_op != M_NONE) || (ex_mem.npu_op != N_NONE);
assign wb_data      = use_mem_wb ? mem_wb.result : ex_mem.result;
assign rf_we        = (state == WB) && (use_mem_wb ? mem_wb.reg_write : ex_mem.reg_write);
assign scalar_en    = (state == MEM_START) && (ex_mem.mem_op != M_NONE);
assign scalar_we    = (ex_mem.mem_op == M_SW);
assign scalar_addr  = ex_mem.result;
assign scalar_wdata = ex_mem.src;
assign dma_start    = (state == MEM_START) && ((ex_mem.npu_op == N_LOAD) || (ex_mem.npu_op == N_STORE));
assign dma_store    = (ex_mem.npu_op == N_STORE);
assign gemm_start   = (state == MEM_START) && (ex_mem.npu_op == N_GEMM);
assign arg_start    = (state == MEM_START) && (ex_mem.npu_op == N_ARG);
assign dma_src      = ex_mem.src;
assign dma_dst      = ex_mem.dst;
assign dma_len      = ex_mem.len;

always_comb begin
    owner        = 2'd0;
    awaited_done = 1'b0;

    if ((state == MEM_START) || (state == MEM_WAIT)) begin
        case (ex_mem.npu_op)
            N_LOAD, N_STORE: owner = 2'd1;
            N_GEMM:          owner = 2'd2;
            N_ARG:           owner = 2'd3;
            default:         owner = 2'd0;
        endcase
    end

    case (ex_mem.npu_op)
        N_LOAD, N_STORE: awaited_done = dma_done;
        N_GEMM:          awaited_done = gemm_done;
        N_ARG:           awaited_done = arg_done;
        default:         awaited_done = 1'b0;
    endcase
end

always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
        state            <= IDLE;
        pc               <= 32'd0;
        if_id            <= 32'd0;
        done             <= 1'b0;
        id_ex            <= '0;
        ex_mem           <= '0;
        mem_wb           <= '0;
    end else begin
        done <= 1'b0;
        case (state)
            IDLE: begin
                if (start) begin
                    pc    <= 32'd0;
                    state <= IF_REQ;
                end
            end

            IF_REQ: begin
                state <= IF_CAPTURE;
            end

            IF_CAPTURE: begin
                if_id <= imem_rdata;
                state <= ID;
            end

            ID: begin
                id_ex.pc       <= pc;
                id_ex.rs1_data <= r1;
                id_ex.rs2_data <= r2;
                id_ex.rs3_data <= r3;
                id_ex.imm      <= immediate;
                id_ex.rd       <= if_id[9:7];
                id_ex.csr_addr <= csr_addr;
                id_ex.c        <= decoded;
                state          <= EX;
            end

            EX: begin
                if (id_ex.c.wb_sel == 3'd1)
                    ex_mem.result <= id_ex.pc + 32'd4;
                else if (id_ex.c.wb_sel == 3'd2)
                    ex_mem.result <= csr_rdata;
                else
                    ex_mem.result <= alu_y;

                if ((id_ex.c.branch_op == B_JAL) ||
                    ((id_ex.c.branch_op == B_EQ) && (id_ex.rs1_data == id_ex.rs2_data)) ||
                    ((id_ex.c.branch_op == B_NE) && (id_ex.rs1_data != id_ex.rs2_data)))
                    ex_mem.pc_next <= id_ex.pc + id_ex.imm;
                else
                    ex_mem.pc_next <= id_ex.pc + 32'd4;

                ex_mem.rd        <= id_ex.rd;
                ex_mem.reg_write <= id_ex.c.reg_write;
                ex_mem.wb_sel    <= id_ex.c.wb_sel;
                ex_mem.mem_op    <= id_ex.c.mem_op;
                ex_mem.npu_op    <= id_ex.c.npu_op;
                ex_mem.csr_op    <= id_ex.c.csr_op;
                ex_mem.csr_addr  <= id_ex.csr_addr;
                ex_mem.csr_wdata <= (id_ex.c.csr_op == C_SET) ? id_ex.imm : id_ex.rs1_data;
                ex_mem.sys_op    <= id_ex.c.sys_op;
                ex_mem.src       <= (id_ex.c.mem_op == M_SW) ? id_ex.rs2_data : id_ex.rs1_data;
                ex_mem.dst       <= id_ex.rs2_data;
                ex_mem.len       <= id_ex.rs3_data;

                if ((id_ex.c.mem_op != M_NONE) || (id_ex.c.npu_op != N_NONE))
                    state <= MEM_START;
                else
                    state <= WB;
            end

            MEM_START: begin
                if (ex_mem.mem_op == M_SW) begin
                    mem_wb.result    <= ex_mem.result;
                    mem_wb.pc_next   <= ex_mem.pc_next;
                    mem_wb.rd        <= ex_mem.rd;
                    mem_wb.reg_write <= ex_mem.reg_write;
                    state            <= WB;
                end else begin
                    state <= MEM_WAIT;
                end
            end

            MEM_WAIT: begin
                if ((ex_mem.mem_op == M_LW) || awaited_done) begin
                    mem_wb.result    <= (ex_mem.mem_op == M_LW) ? dmem_rdata : {28'd0, arg_result};
                    mem_wb.pc_next   <= ex_mem.pc_next;
                    mem_wb.rd        <= ex_mem.rd;
                    mem_wb.reg_write <= ex_mem.reg_write;
                    state            <= WB;
                end
            end

            WB: begin
                if (ex_mem.sys_op == S_END) begin
                    done  <= 1'b1;
                    state <= HALTED;
                end else begin
                    pc    <= use_mem_wb ? mem_wb.pc_next : ex_mem.pc_next;
                    state <= IF_REQ;
                end
            end

            HALTED: begin end

            default: begin
                state <= IDLE;
            end
        endcase
    end
end

endmodule
