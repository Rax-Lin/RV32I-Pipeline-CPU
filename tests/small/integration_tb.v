module integration_tb;
reg clk=0,rst=1;
always #5 clk=~clk;
CPU #(.MEM_FILE("build/integration.hex")) dut(.clk_i(clk),.rst_i(rst),.trap_ack_i(1'b0),.trap_resume_pc_i(32'b0));
integer cycle;
initial begin
 repeat(3) @(posedge clk);
 @(negedge clk) rst=0;
 dut.data_cache.main_memory[128]=32'hbadc0de;
 for(cycle=0;cycle<3000;cycle=cycle+1) begin
  @(negedge clk);
  if(dut.data_cache.main_memory[128] !== 32'hbadc0de) begin
   $display("C program returned %0d at cycle %0d",dut.data_cache.main_memory[128],cycle);
   if(dut.data_cache.main_memory[128] !== 0) $fatal(1);
   $display("PASS: compiled RV32IM C integration");
   $finish;
  end
 end
 $fatal(1,"timeout waiting for C program completion");
end
endmodule
