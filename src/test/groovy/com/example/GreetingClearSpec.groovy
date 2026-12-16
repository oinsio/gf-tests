package com.example

import spock.lang.Specification
import spock.lang.TempDir

import java.nio.file.Files
import java.nio.file.Path

class GreetingClearSpec extends Specification {

    @TempDir
    Path tempDir

    private String clear(Path file) {
        def output = new ByteArrayOutputStream()
        HelloWorld.clear(new PrintStream(output), file)
        output.toString().trim()
    }

    def "removes several greetings and reports the count"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "2026-01-01 10:00 a\n2026-01-01 10:01 b\n2026-01-01 10:02 c\n")

        expect:
        clear(file) == "Removed 3 greetings."
        Files.readAllLines(file).isEmpty()
    }

    def "uses the singular for one greeting"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "2026-01-01 10:00 a\n")

        expect:
        clear(file) == "Removed 1 greeting."
        Files.readAllLines(file).isEmpty()
    }

    def "counts legacy lines without timestamp"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "2026-01-01 10:00 a\nlegacy\n")

        expect:
        clear(file) == "Removed 2 greetings."
        Files.readAllLines(file).isEmpty()
    }

    def "reports zero for an empty file"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.createFile(file)

        expect:
        clear(file) == "Removed 0 greetings."
    }

    def "reports zero and does not create a missing file"() {
        given:
        def file = tempDir.resolve("greetings.txt")

        expect:
        clear(file) == "Removed 0 greetings."
        !Files.exists(file)
    }
}
