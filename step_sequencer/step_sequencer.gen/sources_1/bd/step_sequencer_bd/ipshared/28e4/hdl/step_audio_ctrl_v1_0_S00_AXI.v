`timescale 1 ns / 1 ps

module step_audio_ctrl_v1_0_S00_AXI #
(
    parameter integer C_S_AXI_DATA_WIDTH = 32,
    parameter integer C_S_AXI_ADDR_WIDTH = 5
)
(
    input wire audio_mclk,

    output wire ac_bclk,
    output wire ac_pblrc,
    output wire ac_pbdat,
    output wire ac_muten,

    input wire S_AXI_ACLK,
    input wire S_AXI_ARESETN,

    input wire [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR,
    input wire [2:0] S_AXI_AWPROT,
    input wire S_AXI_AWVALID,
    output wire S_AXI_AWREADY,

    input wire [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA,
    input wire [(C_S_AXI_DATA_WIDTH/8)-1:0] S_AXI_WSTRB,
    input wire S_AXI_WVALID,
    output wire S_AXI_WREADY,

    output wire [1:0] S_AXI_BRESP,
    output wire S_AXI_BVALID,
    input wire S_AXI_BREADY,

    input wire [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR,
    input wire [2:0] S_AXI_ARPROT,
    input wire S_AXI_ARVALID,
    output wire S_AXI_ARREADY,

    output wire [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
    output wire [1:0] S_AXI_RRESP,
    output wire S_AXI_RVALID,
    input wire S_AXI_RREADY
);

    reg [C_S_AXI_ADDR_WIDTH-1:0] axi_awaddr;
    reg axi_awready;
    reg axi_wready;
    reg [1:0] axi_bresp;
    reg axi_bvalid;

    reg [C_S_AXI_ADDR_WIDTH-1:0] axi_araddr;
    reg axi_arready;
    reg [C_S_AXI_DATA_WIDTH-1:0] axi_rdata;
    reg [1:0] axi_rresp;
    reg axi_rvalid;

    reg [31:0] slv_reg0;
    reg [31:0] slv_reg1;
    reg [31:0] slv_reg2;
    reg [31:0] slv_reg3;
    reg [31:0] slv_reg4;
    reg [31:0] slv_reg5;
    reg [31:0] slv_reg6;
    reg [31:0] slv_reg7;

    wire slv_reg_wren;

    wire [2:0] current_step;
    wire engine_running;
    wire [31:0] status_word;
    reg [31:0] reg_data_out;

    (* ASYNC_REG = "TRUE" *) reg audio_reset_meta;
    (* ASYNC_REG = "TRUE" *) reg audio_resetn_sync;

    (* ASYNC_REG = "TRUE" *) reg [2:0] current_step_meta_axi;
    (* ASYNC_REG = "TRUE" *) reg [2:0] current_step_sync_axi;
    (* ASYNC_REG = "TRUE" *) reg engine_running_meta_axi;
    (* ASYNC_REG = "TRUE" *) reg engine_running_sync_axi;

    assign S_AXI_AWREADY = axi_awready;
    assign S_AXI_WREADY  = axi_wready;
    assign S_AXI_BRESP  = axi_bresp;
    assign S_AXI_BVALID = axi_bvalid;

    assign S_AXI_ARREADY = axi_arready;
    assign S_AXI_RDATA   = axi_rdata;
    assign S_AXI_RRESP   = axi_rresp;
    assign S_AXI_RVALID  = axi_rvalid;

    assign slv_reg_wren =
        axi_awready && S_AXI_AWVALID &&
        axi_wready  && S_AXI_WVALID;

    assign status_word =
        {28'd0, current_step_sync_axi, engine_running_sync_axi};

    always @(posedge audio_mclk) begin
        if (!S_AXI_ARESETN) begin
            audio_reset_meta  <= 1'b0;
            audio_resetn_sync <= 1'b0;
        end
        else begin
            audio_reset_meta  <= 1'b1;
            audio_resetn_sync <= audio_reset_meta;
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            current_step_meta_axi   <= 3'd0;
            current_step_sync_axi   <= 3'd0;
            engine_running_meta_axi <= 1'b0;
            engine_running_sync_axi <= 1'b0;
        end
        else begin
            current_step_meta_axi   <= current_step;
            current_step_sync_axi   <= current_step_meta_axi;
            engine_running_meta_axi <= engine_running;
            engine_running_sync_axi <= engine_running_meta_axi;
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_awready <= 1'b0;
            axi_awaddr  <= {C_S_AXI_ADDR_WIDTH{1'b0}};
            axi_wready  <= 1'b0;
            axi_bvalid  <= 1'b0;
            axi_bresp   <= 2'b00;
        end
        else begin
            if (!axi_awready && S_AXI_AWVALID && S_AXI_WVALID) begin
                axi_awready <= 1'b1;
                axi_awaddr  <= S_AXI_AWADDR;
            end
            else begin
                axi_awready <= 1'b0;
            end

            if (!axi_wready && S_AXI_WVALID && S_AXI_AWVALID) begin
                axi_wready <= 1'b1;
            end
            else begin
                axi_wready <= 1'b0;
            end

            if (slv_reg_wren && !axi_bvalid) begin
                axi_bvalid <= 1'b1;
                axi_bresp  <= 2'b00;
            end
            else if (axi_bvalid && S_AXI_BREADY) begin
                axi_bvalid <= 1'b0;
            end
        end
    end

    always @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            axi_arready <= 1'b0;
            axi_araddr  <= {C_S_AXI_ADDR_WIDTH{1'b0}};
            axi_rvalid  <= 1'b0;
            axi_rresp   <= 2'b00;
            axi_rdata   <= {C_S_AXI_DATA_WIDTH{1'b0}};
        end
        else begin
            if (!axi_arready && S_AXI_ARVALID) begin
                axi_arready <= 1'b1;
                axi_araddr  <= S_AXI_ARADDR;
            end
            else begin
                axi_arready <= 1'b0;
            end

            if (axi_arready && S_AXI_ARVALID && !axi_rvalid) begin
                axi_rvalid <= 1'b1;
                axi_rresp  <= 2'b00;
                axi_rdata  <= reg_data_out;
            end
            else if (axi_rvalid && S_AXI_RREADY) begin
                axi_rvalid <= 1'b0;
            end
        end
    end

    always @(*) begin
        case (axi_araddr[4:2])
            3'h0: reg_data_out = slv_reg0;
            3'h1: reg_data_out = slv_reg1;
            3'h2: reg_data_out = slv_reg2;
            3'h3: reg_data_out = slv_reg3;
            3'h4: reg_data_out = status_word;
            3'h5: reg_data_out = slv_reg5;
            3'h6: reg_data_out = slv_reg6;
            3'h7: reg_data_out = slv_reg7;
            default: reg_data_out = 32'd0;
        endcase
    end

    always @(posedge S_AXI_ACLK) begin
        if (!S_AXI_ARESETN) begin
            slv_reg0 <= 32'd0;
            slv_reg1 <= 32'd120;
            slv_reg2 <= 32'd160;
            slv_reg3 <= 32'h2D2D;
            slv_reg4 <= 32'd0;
            slv_reg5 <= 32'd0;
            slv_reg6 <= 32'd0;
            slv_reg7 <= 32'd0;
        end
        else if (slv_reg_wren) begin
            case (axi_awaddr[4:2])

                3'h0: begin
                    if (S_AXI_WSTRB[0])
                        slv_reg0[7:0] <= S_AXI_WDATA[7:0];
                    if (S_AXI_WSTRB[1])
                        slv_reg0[15:8] <= S_AXI_WDATA[15:8];
                    if (S_AXI_WSTRB[2])
                        slv_reg0[23:16] <= S_AXI_WDATA[23:16];
                    if (S_AXI_WSTRB[3])
                        slv_reg0[31:24] <= S_AXI_WDATA[31:24];
                end

                3'h1: begin
                    if (S_AXI_WSTRB[0])
                        slv_reg1[7:0] <= S_AXI_WDATA[7:0];
                    if (S_AXI_WSTRB[1])
                        slv_reg1[15:8] <= S_AXI_WDATA[15:8];
                    if (S_AXI_WSTRB[2])
                        slv_reg1[23:16] <= S_AXI_WDATA[23:16];
                    if (S_AXI_WSTRB[3])
                        slv_reg1[31:24] <= S_AXI_WDATA[31:24];
                end

                3'h2: begin
                    if (S_AXI_WSTRB[0])
                        slv_reg2[7:0] <= S_AXI_WDATA[7:0];
                    if (S_AXI_WSTRB[1])
                        slv_reg2[15:8] <= S_AXI_WDATA[15:8];
                    if (S_AXI_WSTRB[2])
                        slv_reg2[23:16] <= S_AXI_WDATA[23:16];
                    if (S_AXI_WSTRB[3])
                        slv_reg2[31:24] <= S_AXI_WDATA[31:24];
                end

                3'h3: begin
                    if (S_AXI_WSTRB[0])
                        slv_reg3[7:0] <= S_AXI_WDATA[7:0];
                    if (S_AXI_WSTRB[1])
                        slv_reg3[15:8] <= S_AXI_WDATA[15:8];
                    if (S_AXI_WSTRB[2])
                        slv_reg3[23:16] <= S_AXI_WDATA[23:16];
                    if (S_AXI_WSTRB[3])
                        slv_reg3[31:24] <= S_AXI_WDATA[31:24];
                end

                default: begin
                end

            endcase
        end
    end

    step_audio_engine audio_engine_i (
        .audio_mclk(audio_mclk),
        .resetn(audio_resetn_sync),

        .run_cmd(slv_reg0[0]),
        .tempo_cmd(slv_reg1[7:0]),
        .volume_cmd(slv_reg2[7:0]),
        .pattern_cmd(slv_reg3[15:0]),

        .ac_bclk(ac_bclk),
        .ac_pblrc(ac_pblrc),
        .ac_pbdat(ac_pbdat),
        .ac_muten(ac_muten),

        .current_step(current_step),
        .running(engine_running)
    );

endmodule


module step_audio_engine
(
    input wire audio_mclk,
    input wire resetn,

    input wire run_cmd,
    input wire [7:0] tempo_cmd,
    input wire [7:0] volume_cmd,
    input wire [15:0] pattern_cmd,

    output reg ac_bclk,
    output reg ac_pblrc,
    output reg ac_pbdat,
    output wire ac_muten,

    output reg [2:0] current_step,
    output wire running
);

    (* ASYNC_REG = "TRUE" *) reg run_meta;
    (* ASYNC_REG = "TRUE" *) reg run_sync;

    (* ASYNC_REG = "TRUE" *) reg [7:0] tempo_meta;
    (* ASYNC_REG = "TRUE" *) reg [7:0] tempo_sync;

    (* ASYNC_REG = "TRUE" *) reg [7:0] volume_meta;
    (* ASYNC_REG = "TRUE" *) reg [7:0] volume_sync;

    (* ASYNC_REG = "TRUE" *) reg [15:0] pattern_meta;
    (* ASYNC_REG = "TRUE" *) reg [15:0] pattern_sync;

    reg running_d;

    reg [1:0] bclk_div;
    reg [5:0] bit_count;

    reg [31:0] sample_count;
    reg [31:0] left_shift;
    reg [31:0] right_shift;

    reg [15:0] kick_env;
    reg [15:0] snare_env;
    reg [15:0] hat_env;

    reg [15:0] kick_phase;
    reg [15:0] noise_lfsr;

    reg signed [15:0] kick_component;
    reg signed [15:0] snare_component;
    reg signed [15:0] hat_component;

    reg signed [31:0] kick_level;
    reg signed [31:0] snare_level;
    reg signed [31:0] hat_level;

    reg signed [31:0] mix_value;
    reg signed [31:0] volume_extended;
    reg signed [31:0] scaled_value;
    reg signed [15:0] synthesized_sample;

    wire [7:0] tempo_limited;
    wire [31:0] step_period_samples;
    wire [2:0] next_step;

    assign running = run_sync;

    assign ac_muten = run_sync;

    assign tempo_limited =
        (tempo_sync < 8'd60)  ? 8'd60  :
        (tempo_sync > 8'd180) ? 8'd180 :
                                tempo_sync;

    assign step_period_samples = 32'd1439040 / tempo_limited;

    assign next_step =
        (current_step == 3'd7) ? 3'd0 :
                                current_step + 3'd1;

    function [1:0] pattern_for_step;
        input [15:0] p;
        input [2:0] s;
        begin
            case (s)
                3'd0: pattern_for_step = p[1:0];
                3'd1: pattern_for_step = p[3:2];
                3'd2: pattern_for_step = p[5:4];
                3'd3: pattern_for_step = p[7:6];
                3'd4: pattern_for_step = p[9:8];
                3'd5: pattern_for_step = p[11:10];
                3'd6: pattern_for_step = p[13:12];
                3'd7: pattern_for_step = p[15:14];
                default: pattern_for_step = 2'd0;
            endcase
        end
    endfunction

    always @(*) begin
        kick_component  = 16'sd0;
        snare_component = 16'sd0;
        hat_component   = 16'sd0;

        kick_level  = 32'sd0;
        snare_level = 32'sd0;
        hat_level   = 32'sd0;

        // Smoothly decay each percussion sound.
        if (kick_env != 16'd0) begin
            kick_level = (32'sd24000 * $signed({1'b0, kick_env})) >>> 16;

            if (kick_phase[15])
                kick_component = -$signed(kick_level[15:0]);
            else
                kick_component = $signed(kick_level[15:0]);
        end

        if (snare_env != 16'd0) begin
            snare_level = (32'sd16000 * $signed({1'b0, snare_env})) >>> 16;

            if (noise_lfsr[0])
                snare_component = $signed(snare_level[15:0]);
            else
                snare_component = -$signed(snare_level[15:0]);
        end

        if (hat_env != 16'd0) begin
            hat_level = (32'sd10000 * $signed({1'b0, hat_env})) >>> 16;

            if (noise_lfsr[3])
                hat_component = $signed(hat_level[15:0]);
            else
                hat_component = -$signed(hat_level[15:0]);
        end

        mix_value =
            {{16{kick_component[15]}}, kick_component} +
            {{16{snare_component[15]}}, snare_component} +
            {{16{hat_component[15]}}, hat_component};

        volume_extended = {24'd0, volume_sync};
        scaled_value = (mix_value * volume_extended) >>> 8;

        if (scaled_value > 32'sd32767)
            synthesized_sample = 16'sh7FFF;
        else if (scaled_value < -32'sd32768)
            synthesized_sample = 16'sh8000;
        else
            synthesized_sample = scaled_value[15:0];
    end

    always @(posedge audio_mclk) begin
        if (!resetn) begin
            run_meta       <= 1'b0;
            run_sync       <= 1'b0;

            tempo_meta     <= 8'd120;
            tempo_sync     <= 8'd120;

            volume_meta    <= 8'd160;
            volume_sync    <= 8'd160;

            pattern_meta   <= 16'h2D2D;
            pattern_sync   <= 16'h2D2D;

            running_d      <= 1'b0;

            ac_bclk        <= 1'b0;
            ac_pblrc       <= 1'b0;
            ac_pbdat       <= 1'b0;

            current_step   <= 3'd0;
            bclk_div       <= 2'd0;
            bit_count      <= 6'd0;

            sample_count   <= 32'd0;
            left_shift     <= 32'd0;
            right_shift    <= 32'd0;

            kick_env       <= 16'd0;
            snare_env      <= 16'd0;
            hat_env        <= 16'd0;

            kick_phase     <= 16'd0;
            noise_lfsr     <= 16'h1ACE;
        end
        else begin
            run_meta     <= run_cmd;
            run_sync     <= run_meta;

            tempo_meta   <= tempo_cmd;
            tempo_sync   <= tempo_meta;

            volume_meta  <= volume_cmd;
            volume_sync  <= volume_meta;

            pattern_meta <= pattern_cmd;
            pattern_sync <= pattern_meta;

            if (bclk_div == 2'd1) begin
                bclk_div <= 2'd0;

                if (ac_bclk == 1'b1) begin
                    ac_bclk <= 1'b0;

                    if (bit_count == 6'd0) begin
                        ac_pblrc <= 1'b0;
                        ac_pbdat <= synthesized_sample[15];

                        left_shift <= {
                            {8{synthesized_sample[15]}},
                            synthesized_sample,
                            8'd0
                        };
                    end
                    else if (bit_count < 6'd32) begin
                        ac_pbdat <= left_shift[31];
                        left_shift <= {left_shift[30:0], 1'b0};
                    end
                    else if (bit_count == 6'd32) begin
                        ac_pblrc <= 1'b1;
                        ac_pbdat <= synthesized_sample[15];

                        right_shift <= {
                            {8{synthesized_sample[15]}},
                            synthesized_sample,
                            8'd0
                        };
                    end
                    else begin
                        ac_pbdat <= right_shift[31];
                        right_shift <= {right_shift[30:0], 1'b0};
                    end

                    if (bit_count == 6'd63) begin
                        bit_count <= 6'd0;

                        if (run_sync) begin
                            if (kick_env > 16'd30)
                                kick_env <= kick_env - 16'd30;
                            else
                                kick_env <= 16'd0;

                            if (snare_env > 16'd90)
                                snare_env <= snare_env - 16'd90;
                            else
                                snare_env <= 16'd0;

                            if (hat_env > 16'd180)
                                hat_env <= hat_env - 16'd180;
                            else
                                hat_env <= 16'd0;

                            kick_phase <= kick_phase + 16'd120 + (kick_env >> 7);

                            noise_lfsr <= {
                                noise_lfsr[14:0],
                                noise_lfsr[15] ^
                                noise_lfsr[13] ^
                                noise_lfsr[12] ^
                                noise_lfsr[10]
                            };

                            if (!running_d) begin
                                current_step <= 3'd0;
                                sample_count <= 32'd0;

                                case (pattern_for_step(pattern_sync, 3'd0))
                                    2'd1: begin
                                        kick_env  <= 16'hFFFF;
                                        snare_env <= 16'd0;
                                        hat_env   <= 16'd0;
                                    end

                                    2'd2: begin
                                        kick_env  <= 16'd0;
                                        snare_env <= 16'hFFFF;
                                        hat_env   <= 16'd0;
                                    end

                                    2'd3: begin
                                        kick_env  <= 16'd0;
                                        snare_env <= 16'd0;
                                        hat_env   <= 16'hFFFF;
                                    end

                                    default: begin
                                        kick_env  <= 16'd0;
                                        snare_env <= 16'd0;
                                        hat_env   <= 16'd0;
                                    end
                                endcase
                            end
                            else if (sample_count >= (step_period_samples - 32'd1)) begin
                                sample_count <= 32'd0;
                                current_step <= next_step;

                                case (pattern_for_step(pattern_sync, next_step))
                                    2'd1: begin
                                        kick_env  <= 16'hFFFF;
                                        snare_env <= 16'd0;
                                        hat_env   <= 16'd0;
                                    end

                                    2'd2: begin
                                        kick_env  <= 16'd0;
                                        snare_env <= 16'hFFFF;
                                        hat_env   <= 16'd0;
                                    end

                                    2'd3: begin
                                        kick_env  <= 16'd0;
                                        snare_env <= 16'd0;
                                        hat_env   <= 16'hFFFF;
                                    end

                                    default: begin
                                        kick_env  <= 16'd0;
                                        snare_env <= 16'd0;
                                        hat_env   <= 16'd0;
                                    end
                                endcase
                            end
                            else begin
                                sample_count <= sample_count + 32'd1;
                            end
                        end
                        else begin
                            current_step <= 3'd0;
                            sample_count <= 32'd0;
                            kick_env     <= 16'd0;
                            snare_env    <= 16'd0;
                            hat_env      <= 16'd0;
                            kick_phase   <= 16'd0;
                            noise_lfsr   <= 16'h1ACE;
                        end

                        running_d <= run_sync;
                    end
                    else begin
                        bit_count <= bit_count + 6'd1;
                    end
                end
                else begin
                    ac_bclk <= 1'b1;
                end
            end
            else begin
                bclk_div <= bclk_div + 2'd1;
            end
        end
    end

endmodule