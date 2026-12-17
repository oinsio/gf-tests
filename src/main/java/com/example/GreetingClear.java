package com.example;

import java.io.IOException;
import java.io.PrintStream;
import java.nio.file.Files;
import java.nio.file.Path;

public class GreetingClear {

    static void run(PrintStream out, Path file) throws IOException {
        int count = Files.exists(file) ? Files.readAllLines(file).size() : 0;
        if (count > 0) {
            Files.writeString(file, "");
        }
        out.println(count == 1 ? "Removed 1 greeting." : "Removed " + count + " greetings.");
    }
}
