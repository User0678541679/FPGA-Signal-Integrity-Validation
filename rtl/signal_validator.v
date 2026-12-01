
`timescale 1ns / 1ps

module signal_validator(
    input  wire       sysclk,
    input  wire [1:0] sw,
    input  wire       reset,
    output reg        tx = 1'b0,
    input  wire       rx,
    output wire [3:0] led
);

    reg [15:0] counter = 16'd0;
    reg [15:0] half_period;

    // Synchronize external inputs
    reg [1:0] sw_meta = 2'b00;
    reg [1:0] sw_sync = 2'b00;
    reg [1:0] sw_previous = 2'b00;

    reg reset_meta = 1'b0;
    reg reset_sync = 1'b0;

    // Receiver synchronization
    (* ASYNC_REG = "TRUE" *)
    reg rx_meta = 1'b0;

    (* ASYNC_REG = "TRUE", MARK_DEBUG = "TRUE" *)
    reg rx_sync = 1'b0;

    // Validation counters with ILA debug attributes
    (* MARK_DEBUG = "TRUE" *)
    reg [31:0] sample_count = 32'd0;

    (* MARK_DEBUG = "TRUE" *)
    reg [31:0] error_count = 32'd0;

    reg sample_pending = 1'b0;

    (* MARK_DEBUG = "TRUE" *)
    reg expected_bit = 1'b0;

    (* MARK_DEBUG = "TRUE" *)
    reg compare_pending = 1'b0;

    // Input synchronization
    always @(posedge sysclk) begin
        sw_meta <= sw;
        sw_sync <= sw_meta;
        sw_previous <= sw_sync;

        reset_meta <= reset;
        reset_sync <= reset_meta;

        rx_meta <= rx;
        rx_sync <= rx_meta;
    end

    // Frequency selection
    always @(*) begin
        case (sw_sync)
            2'b00: half_period = 16'd625;
            2'b01: half_period = 16'd63;
            2'b10: half_period = 16'd13;
            2'b11: half_period = 16'd6;
            default: half_period = 16'd625;
        endcase
    end

    // Transmitter and receiver validation logic
    always @(posedge sysclk) begin

        if (reset_sync || sw_sync != sw_previous) begin

            counter <= 16'd0;
            tx <= 1'b0;

            sample_count <= 32'd0;
            error_count <= 32'd0;

            sample_pending <= 1'b0;
            compare_pending <= 1'b0;
            expected_bit <= 1'b0;

        end else begin

            // Generate square wave
            if (counter >= half_period - 1'b1) begin
                counter <= 16'd0;
                tx <= ~tx;
            end else begin
                counter <= counter + 1'b1;
            end

            // Schedule late sample to allow signal settling
            sample_pending <=
                (counter == half_period - 16'd2);

            if (counter == half_period - 16'd2)
                expected_bit <= tx;

            // Account for receiver synchronization
            compare_pending <= sample_pending;

            // Compare synchronized RX with expected TX
            if (compare_pending) begin

                // Increment sample counter
                // Saturate at maximum 32-bit value
                if (sample_count != 32'hFFFFFFFF)
                    sample_count <= sample_count + 1'b1;

                // Increment error counter on mismatch
                if (rx_sync != expected_bit) begin
                    if (error_count != 32'hFFFFFFFF)
                        error_count <= error_count + 1'b1;
                end

            end
        end
    end

    // Onboard status indicators
    assign led[0] = (sample_count != 0);

    assign led[1] = (error_count != 0);

    assign led[2] = (error_count == 0)
                    && (sample_count != 0);

    assign led[3] = sample_count[24];

endmodule
