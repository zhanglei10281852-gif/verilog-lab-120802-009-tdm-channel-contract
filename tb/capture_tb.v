`timescale 1ns / 1ps
module capture_tb;
    reg [0:0] reset_host;
    reg [0:0] reset_bit;
    reg [0:0] fs;
    reg [0:0] data;
    reg [0:0] map_write;
    reg [3:0] map_id;
    reg [2:0] channel;
    reg [2:0] source_slot;
    reg [0:0] map_commit;
    reg [9:0] earliest_frame;
    reg [0:0] map_cancel;
    reg [0:0] live_take;
    reg [0:0] capture_take;
    reg [0:0] row_reset_host;
    reg [0:0] row_reset_bit;
    reg [0:0] row_fs;
    reg [0:0] row_data;
    reg [0:0] row_map_write;
    reg [3:0] row_map_id;
    reg [2:0] row_channel;
    reg [2:0] row_source_slot;
    reg [0:0] row_map_commit;
    reg [9:0] row_earliest_frame;
    reg [0:0] row_map_cancel;
    reg [0:0] row_live_take;
    reg [0:0] row_capture_take;

    reg host_clk = 0;
    always #10 host_clk = ~host_clk;
    reg bit_clk = 0;
    always #160 bit_clk = ~bit_clk;
    reg [1023:0] input_path;
    reg [1023:0] wave_path;
    integer trace;
    integer read_fields;
    integer timestamp_ns;
    integer previous_ns;
    integer rows;

    always @(fs) begin
        #0.001;
        $display("raw group=0 ns=%0d fs=%0d", $time, fs);
    end
    always @(map_write or map_commit or map_cancel or map_id) begin
        #0.001;
        $display("raw group=1 ns=%0d map_write=%0d map_commit=%0d map_cancel=%0d map_id=%0d", $time, map_write, map_commit, map_cancel, map_id);
    end
    always @(reset_bit or capture_take or live_take) begin
        #0.001;
        $display("raw group=2 ns=%0d reset_bit=%0d capture_take=%0d live_take=%0d", $time, reset_bit, capture_take, live_take);
    end

    initial begin
        reset_host = 0;
        reset_bit = 0;
        fs = 0;
        data = 0;
        map_write = 0;
        map_id = 0;
        channel = 0;
        source_slot = 0;
        map_commit = 0;
        earliest_frame = 0;
        map_cancel = 0;
        live_take = 0;
        capture_take = 0;
        rows = 0;
        previous_ns = 0;
        if (!$value$plusargs("input=%s", input_path) || !$value$plusargs("wave=%s", wave_path))
            $finish_and_return(2);
        trace = $fopen(input_path, "r");
        if (trace == 0)
            $finish_and_return(3);
        $dumpfile(wave_path);
        $dumpvars(0, capture_tb);
        while (!$feof(trace)) begin
            read_fields = $fscanf(trace, "%d %h %h %h %h %h %h %h %h %h %h %h %h %h", timestamp_ns,
                       row_reset_host,
                       row_reset_bit,
                       row_fs,
                       row_data,
                       row_map_write,
                       row_map_id,
                       row_channel,
                       row_source_slot,
                       row_map_commit,
                       row_earliest_frame,
                       row_map_cancel,
                       row_live_take,
                       row_capture_take);
            if (read_fields == 14) begin
                if (timestamp_ns < previous_ns)
                    $finish_and_return(4);
                #(timestamp_ns - previous_ns);
                previous_ns = timestamp_ns;
            reset_host = row_reset_host;
            reset_bit = row_reset_bit;
            fs = row_fs;
            data = row_data;
            map_write = row_map_write;
            map_id = row_map_id;
            channel = row_channel;
            source_slot = row_source_slot;
            map_commit = row_map_commit;
            earliest_frame = row_earliest_frame;
            map_cancel = row_map_cancel;
            live_take = row_live_take;
            capture_take = row_capture_take;
                rows = rows + 1;
            end else if (!$feof(trace))
                $finish_and_return(5);
        end
        $fclose(trace);
        if (rows == 0)
            $finish_and_return(6);
        #40;
        $display("capture_rows=%0d last_input_ns=%0d", rows, previous_ns);
        $finish;
    end
endmodule
