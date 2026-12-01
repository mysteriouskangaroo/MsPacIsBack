import ghidra.app.script.GhidraScript;
import ghidra.program.model.listing.Instruction;
import ghidra.program.model.listing.InstructionIterator;
import java.io.PrintWriter;
import java.nio.charset.StandardCharsets;

public class ExportMsPacMan extends GhidraScript {
    public void run() throws Exception {
        String[] args = getScriptArgs();
        try(PrintWriter out = new PrintWriter(args[0], StandardCharsets.UTF_8)) {
            out.println("Static Z80 analysis listing: " + currentProgram.getName());
            out.println("Decode-switch side effects require tracing in MAME. This is not assembler input.");
            InstructionIterator it = currentProgram.getListing().getInstructions(true);
            int count=0;
            while(it.hasNext()) {
                Instruction ins = it.next();
                StringBuilder hex = new StringBuilder();
                for(byte b : ins.getBytes()) hex.append(String.format("%02X", b & 255));
                out.printf("%s  %-10s %s%n",ins.getAddress(),hex.toString(),ins.toString());
                count++;
            }
            out.println("Instructions: " + count);
        }
        println("Exported annotated bank listing to " + args[0]);
    }
}
