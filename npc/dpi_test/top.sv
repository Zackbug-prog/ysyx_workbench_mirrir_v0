module top;

    import "DPI-C" function void npc_trap();

    initial begin
        $display("Simulation started");

        $display("Executing ebreak...");

        npc_trap();

        $display("Returned from C++ function");

        $finish;
    end

endmodule
