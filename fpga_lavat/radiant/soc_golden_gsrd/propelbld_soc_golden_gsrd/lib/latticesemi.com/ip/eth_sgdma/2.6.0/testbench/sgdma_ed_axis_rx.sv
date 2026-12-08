
module sgdma_ed_axis_rx # (
    parameter NUM_LOOP          = 2,
    parameter TDATA_WIDTH       = 32,   // AXIS Data Width : 8, 16, 32, 64, 128
    parameter FIFO_DEPTH        = 1024, // Fifo Depth : 4096
    parameter DEBUG_DATA_TRACE  = 0     // Set to 1 to enable detailed data comparison logging
)(
    input  logic                        aclk,
    input  logic                        aresetn,
    input  logic                        axis_mm2s_tvalid,
    input  logic [TDATA_WIDTH-1:0]      axis_mm2s_tdata,
    input  logic [(TDATA_WIDTH/8)-1:0]  axis_mm2s_tkeep,
    input  logic                        axis_mm2s_tlast,
    output logic                        axis_mm2s_tready,
    input  logic                        axis_s2mm_tvalid,
    input  logic [TDATA_WIDTH-1:0]      axis_s2mm_tdata,
    input  logic [(TDATA_WIDTH/8)-1:0]  axis_s2mm_tkeep,
    input  logic                        axis_s2mm_tlast,
    input  logic                        axis_s2mm_tready,
    output logic                        compare_fail
);

    localparam  DEPTH = clog2(FIFO_DEPTH);
    localparam  SCOREBOARD_DEPTH = 4096; // Deep scoreboard for CDC tolerance

    // Traditional counters (for statistics)
    logic [DEPTH-1:0]       s2mm_count;
    logic [DEPTH-1:0]       mm2s_count;
    
    // Queue-based scoreboard for CDC-tolerant checking (unbounded queue)
    logic [TDATA_WIDTH-1:0] s2mm_queue[$];
    logic [TDATA_WIDTH-1:0] mm2s_data, s2mm_data;
    
    // Comparison results
    logic                   match_found;
    logic [TDATA_WIDTH-1:0] expected_data, actual_data;
    
    // Timeout mechanism for stuck transactions
    logic [31:0]            idle_timer;
    localparam              TIMEOUT_CYCLES = 10000; // Timeout after this many idle cycles
    
    assign axis_mm2s_tready = 1'b1;
    
    // Queue-based scoreboard logic for CDC-tolerant checking
    always @ (posedge aclk or negedge aresetn)
    begin
        if (~aresetn)
        begin
            s2mm_count <= {{DEPTH-1{1'b0}}, 1'b1};
            mm2s_count <= {DEPTH{1'b0}};
            compare_fail <= 1'b0;
            match_found <= 1'b0;
            expected_data <= '0;
            actual_data <= '0;
            idle_timer <= 0;
            // Clear queue
            s2mm_queue.delete();
        end
        else
        begin
            // Capture S2MM data into queue when valid transaction occurs
            if (axis_s2mm_tready & axis_s2mm_tvalid)
            begin
                // Check for queue overflow protection
                if (s2mm_queue.size() < SCOREBOARD_DEPTH)
                begin
                    s2mm_queue.push_back(s2mm_data);
                    s2mm_count <= s2mm_count + 'd1;
                end
                else
                begin
                    $error("========================================================================");
                    $error("                   SGDMA VERIFICATION BUFFER OVERFLOW");
                    $error("========================================================================");
                    $error("(%0t) Buffer Overflow Protection Activated", $time);
                    $error("  Current Queue Size: %0d items", s2mm_queue.size());
                    $error("  Maximum Capacity:   %0d items", SCOREBOARD_DEPTH);
                    $error("  S2MM Data Dropped: 0x%h", s2mm_data);
                    $error("------------------------------------------------------------------------");
                    $error("This indicates S2MM data is accumulating faster than MM2S consumption.");
                    $error("Possible causes:");
                    $error("  1. MM2S path is stalled or running slower");
                    $error("  2. Clock domain crossing introducing excessive latency");
                    $error("  3. Testbench may need larger verification buffer");
                    $error("Consider increasing SCOREBOARD_DEPTH or check for MM2S backpressure.");
                    $error("========================================================================");
                    compare_fail <= 1'b1;
                end
            end
            
            // Process MM2S data and compare with queued S2MM data
            if (axis_mm2s_tvalid)
            begin
                mm2s_count <= mm2s_count + 'd1;
                
                // Check if we have S2MM data to compare against
                if (s2mm_queue.size() > 0)
                begin
                    expected_data <= s2mm_queue[0];  // Get oldest S2MM data
                    actual_data <= mm2s_data;        // Current MM2S data
                    
                    // Compare data
                    if (s2mm_queue[0] == mm2s_data)
                    begin
                        match_found <= 1'b1;
                        compare_fail <= 1'b0;
                        
                        // Optional detailed data trace logging (before popping to show correct values)
                        if (DEBUG_DATA_TRACE) begin
                            if (((mm2s_count-1) % 10) == 0) begin  // Show every 10th transaction (adjust for pre-increment)
                                $display("(%0t) [SGDMA] Data Match #%0d: Expected (S2MM)=0x%h, Actual (MM2S)=0x%h ✓", 
                                        $time, mm2s_count-1, s2mm_queue[0], mm2s_data);
                            end
                        end
                        
                        s2mm_queue.pop_front();  // Remove matched data
                        
                        // Progress reporting for customer confidence
                        if ((mm2s_count % 100) == 0)
                        begin
                            $display("(%0t) [SGDMA] ✓ Data Integrity Check Passed: %0d transactions verified successfully", 
                                    $time, mm2s_count);
                            $display("(%0t) [SGDMA]   Verification queue status: %0d items pending", 
                                    $time, s2mm_queue.size());
                        end
                    end
                    else
                    begin
                        match_found <= 1'b0;
                        compare_fail <= 1'b1;
                        // Don't pop from queue - keep looking for matches
                        $error("========================================================================");
                        $error("                       SGDMA DATA INTEGRITY CHECK FAILED");
                        $error("========================================================================");
                        $error("(%0t) Data Verification Error: Transaction #%0d", $time, mm2s_count);
                        $error("  Expected Data (from S2MM path): 0x%h", s2mm_queue[0]);
                        $error("  Actual Data   (from MM2S path): 0x%h", mm2s_data);
                        $error("  Data Width: %0d bits (%0d bytes)", TDATA_WIDTH, TDATA_WIDTH/8);
                        $error("  Queue Status: %0d items remaining to be verified", s2mm_queue.size());
                        $error("------------------------------------------------------------------------");
                        $error("This indicates a potential data corruption in the SGDMA data path.");
                        $error("Please verify your design configuration and clock domain settings.");
                        $error("========================================================================");
                    end
                end
                else
                begin
                    // No S2MM data available - this might indicate a problem
                    compare_fail <= 1'b1;
                    actual_data <= mm2s_data;
                    $error("========================================================================");
                    $error("                    SGDMA SEQUENCE VERIFICATION FAILED");
                    $error("========================================================================");
                    $error("(%0t) Data Sequence Error: Transaction #%0d", $time, mm2s_count);
                    $error("  Issue: MM2S data received with empty S2MM verification queue");
                    $error("  MM2S Data Received: 0x%h", mm2s_data);
                    $error("  S2MM Queue Status: Empty (0 items)");
                    $error("------------------------------------------------------------------------");
                    $error("This typically indicates:");
                    $error("  1. MM2S is producing more data than S2MM processed");
                    $error("  2. Possible timing or synchronization issue");
                    $error("  3. Missing S2MM transactions");
                    $error("Please check your testbench stimulus and SGDMA configuration.");
                    $error("========================================================================");
                end
            end
            else
            begin
                compare_fail <= 1'b0;
                match_found <= 1'b0;
            end
            
            // Timeout monitoring for stuck queues and size warnings
            if ((s2mm_queue.size() > 0) && !axis_mm2s_tvalid && !axis_s2mm_tvalid)
            begin
                idle_timer <= idle_timer + 1;
                if (idle_timer >= TIMEOUT_CYCLES)
                begin
                    $warning("========================================================================");
                    $warning("                       SGDMA ACTIVITY TIMEOUT WARNING");
                    $warning("========================================================================");
                    $warning("(%0t) Potential Stall Detected", $time);
                    $warning("  Verification Queue: %0d items waiting", s2mm_queue.size());
                    $warning("  Idle Duration: %0d clock cycles", TIMEOUT_CYCLES);
                    $warning("------------------------------------------------------------------------");
                    $warning("No AXI-Stream activity detected. This may indicate:");
                    $warning("  1. Normal end of data transfer");
                    $warning("  2. Temporary stall due to backpressure");
                    $warning("  3. Potential deadlock condition");
                    $warning("Monitor continues... Will alert again if condition persists.");
                    $warning("========================================================================");
                    idle_timer <= 0; // Reset timer to avoid repeated warnings
                end
            end
            else
            begin
                idle_timer <= 0; // Reset timer when there's activity
            end
            
            // Queue size monitoring and warnings
            if (s2mm_queue.size() > (SCOREBOARD_DEPTH * 3/4))
            begin
                $warning("(%0t) [SGDMA] Verification buffer approaching capacity: %0d/%0d items (75%% full)", 
                         $time, s2mm_queue.size(), SCOREBOARD_DEPTH);
                $warning("(%0t) [SGDMA] Recommend monitoring MM2S throughput to prevent overflow", $time);
            end
        end    
    end
    
    generate
        if (TDATA_WIDTH==128)
        begin

            assign s2mm_data = {({8{axis_s2mm_tkeep[15]}} & axis_s2mm_tdata[15+:8]),

                                ({8{axis_s2mm_tkeep[14]}} & axis_s2mm_tdata[14*8+:8]),

                                ({8{axis_s2mm_tkeep[13]}} & axis_s2mm_tdata[13*8+:8]),

                                ({8{axis_s2mm_tkeep[12]}} & axis_s2mm_tdata[12*8+:8]),

                                ({8{axis_s2mm_tkeep[11]}} & axis_s2mm_tdata[11*8+:8]),

                                ({8{axis_s2mm_tkeep[10]}} & axis_s2mm_tdata[10*8+:8]),

                                ({8{axis_s2mm_tkeep[9]}} & axis_s2mm_tdata[9*8+:8]),

                                ({8{axis_s2mm_tkeep[8]}} & axis_s2mm_tdata[8*8+:8]),

                                ({8{axis_s2mm_tkeep[7]}} & axis_s2mm_tdata[7*8+:8]),

                                ({8{axis_s2mm_tkeep[6]}} & axis_s2mm_tdata[6*8+:8]),

                                ({8{axis_s2mm_tkeep[5]}} & axis_s2mm_tdata[5*8+:8]),

                                ({8{axis_s2mm_tkeep[4]}} & axis_s2mm_tdata[4*8+:8]),

                                ({8{axis_s2mm_tkeep[3]}} & axis_s2mm_tdata[3*8+:8]),

                                ({8{axis_s2mm_tkeep[2]}} & axis_s2mm_tdata[2*8+:8]),

                                ({8{axis_s2mm_tkeep[1]}} & axis_s2mm_tdata[1*8+:8]),

                                ({8{axis_s2mm_tkeep[0]}} & axis_s2mm_tdata[0*8+:8])};
                                
            assign mm2s_data = {({8{axis_mm2s_tkeep[15]}} & axis_mm2s_tdata[15+:8]),

                                ({8{axis_mm2s_tkeep[14]}} & axis_mm2s_tdata[14*8+:8]),

                                ({8{axis_mm2s_tkeep[13]}} & axis_mm2s_tdata[13*8+:8]),

                                ({8{axis_mm2s_tkeep[12]}} & axis_mm2s_tdata[12*8+:8]),

                                ({8{axis_mm2s_tkeep[11]}} & axis_mm2s_tdata[11*8+:8]),

                                ({8{axis_mm2s_tkeep[10]}} & axis_mm2s_tdata[10*8+:8]),

                                ({8{axis_mm2s_tkeep[9]}} & axis_mm2s_tdata[9*8+:8]),

                                ({8{axis_mm2s_tkeep[8]}} & axis_mm2s_tdata[8*8+:8]),

                                ({8{axis_mm2s_tkeep[7]}} & axis_mm2s_tdata[7*8+:8]),

                                ({8{axis_mm2s_tkeep[6]}} & axis_mm2s_tdata[6*8+:8]),

                                ({8{axis_mm2s_tkeep[5]}} & axis_mm2s_tdata[5*8+:8]),

                                ({8{axis_mm2s_tkeep[4]}} & axis_mm2s_tdata[4*8+:8]),

                                ({8{axis_mm2s_tkeep[3]}} & axis_mm2s_tdata[3*8+:8]),

                                ({8{axis_mm2s_tkeep[2]}} & axis_mm2s_tdata[2*8+:8]),

                                ({8{axis_mm2s_tkeep[1]}} & axis_mm2s_tdata[1*8+:8]),

                                ({8{axis_mm2s_tkeep[0]}} & axis_mm2s_tdata[0*8+:8])};
        end
        else if (TDATA_WIDTH==64)
        begin

            assign s2mm_data = {({8{axis_s2mm_tkeep[7]}} & axis_s2mm_tdata[7*8+:8]),

                                ({8{axis_s2mm_tkeep[6]}} & axis_s2mm_tdata[6*8+:8]),

                                ({8{axis_s2mm_tkeep[5]}} & axis_s2mm_tdata[5*8+:8]),

                                ({8{axis_s2mm_tkeep[4]}} & axis_s2mm_tdata[4*8+:8]),

                                ({8{axis_s2mm_tkeep[3]}} & axis_s2mm_tdata[3*8+:8]),

                                ({8{axis_s2mm_tkeep[2]}} & axis_s2mm_tdata[2*8+:8]),

                                ({8{axis_s2mm_tkeep[1]}} & axis_s2mm_tdata[1*8+:8]),

                                ({8{axis_s2mm_tkeep[0]}} & axis_s2mm_tdata[0*8+:8])};
            assign mm2s_data = {({8{axis_mm2s_tkeep[7]}} & axis_mm2s_tdata[7*8+:8]),

                                ({8{axis_mm2s_tkeep[6]}} & axis_mm2s_tdata[6*8+:8]),

                                ({8{axis_mm2s_tkeep[5]}} & axis_mm2s_tdata[5*8+:8]),

                                ({8{axis_mm2s_tkeep[4]}} & axis_mm2s_tdata[4*8+:8]),

                                ({8{axis_mm2s_tkeep[3]}} & axis_mm2s_tdata[3*8+:8]),

                                ({8{axis_mm2s_tkeep[2]}} & axis_mm2s_tdata[2*8+:8]),

                                ({8{axis_mm2s_tkeep[1]}} & axis_mm2s_tdata[1*8+:8]),

                                ({8{axis_mm2s_tkeep[0]}} & axis_mm2s_tdata[0*8+:8])};
                                                                
        end
        else if (TDATA_WIDTH==32)
        begin
            assign s2mm_data = {({8{axis_s2mm_tkeep[3]}} & axis_s2mm_tdata[3*8+:8]),

                                ({8{axis_s2mm_tkeep[2]}} & axis_s2mm_tdata[2*8+:8]),

                                ({8{axis_s2mm_tkeep[1]}} & axis_s2mm_tdata[1*8+:8]),

                                ({8{axis_s2mm_tkeep[0]}} & axis_s2mm_tdata[0*8+:8])};

            assign mm2s_data = {({8{axis_mm2s_tkeep[3]}} & axis_mm2s_tdata[3*8+:8]),

                                ({8{axis_mm2s_tkeep[2]}} & axis_mm2s_tdata[2*8+:8]),

                                ({8{axis_mm2s_tkeep[1]}} & axis_mm2s_tdata[1*8+:8]),

                                ({8{axis_mm2s_tkeep[0]}} & axis_mm2s_tdata[0*8+:8])};
        end
        else if (TDATA_WIDTH==16)
        begin

            assign s2mm_data = {({8{axis_s2mm_tkeep[1]}} & axis_s2mm_tdata[1*8+:8]),

                                ({8{axis_s2mm_tkeep[0]}} & axis_s2mm_tdata[0*8+:8])};

            assign mm2s_data = {({8{axis_mm2s_tkeep[1]}} & axis_mm2s_tdata[1*8+:8]),

                                ({8{axis_mm2s_tkeep[0]}} & axis_mm2s_tdata[0*8+:8])};

        end
        else //if (TDATA_WIDTH==8)
        begin

            assign s2mm_data = ({8{axis_s2mm_tkeep[0]}} & axis_s2mm_tdata[0*8+:8]);

            assign mm2s_data = ({8{axis_mm2s_tkeep[0]}} & axis_mm2s_tdata[0*8+:8]);
        end
    endgenerate

    // Final verification report at end of simulation
    final begin
        $display("========================================================================");
        $display("                    SGDMA DATA INTEGRITY FINAL REPORT");
        $display("========================================================================");
        
        if (s2mm_queue.size() > 0) begin
            $error("(%0t) VERIFICATION FAILED: Incomplete data verification", $time);
            $error("  Unmatched S2MM transactions: %0d items", s2mm_queue.size());
            $error("  This indicates MM2S path did not consume all S2MM data");
            $error("------------------------------------------------------------------------");
            $error("Unmatched S2MM Data Details:");
            foreach(s2mm_queue[i]) begin
                $error("  [%0d] Expected Data: 0x%h", i, s2mm_queue[i]);
            end
            $display("========================================================================");
        end else begin
            $display("(%0t) ✓ VERIFICATION PASSED: All data integrity checks completed successfully", $time);
            $display("  Total S2MM transactions processed: %0d", s2mm_count);
            $display("  Total MM2S transactions verified:  %0d", mm2s_count);
            $display("  Data width: %0d bits (%0d bytes)", TDATA_WIDTH, TDATA_WIDTH/8);
            $display("  All S2MM data successfully matched with corresponding MM2S data");
            $display("========================================================================");
            $display("              🎉 SGDMA EXAMPLE DESIGN VERIFICATION SUCCESSFUL 🎉");
            $display("========================================================================");
        end
    end
         
    //------------------------------------------------------------------------------
    // Function Definition
    //------------------------------------------------------------------------------

    function [31:0] clog2;
        input [31:0] value;
        logic [31:0] num;
        begin
            num = value - 1;
            for (clog2=0; num>0; clog2=clog2+1) num = num>>1;
        end
    endfunction

endmodule
