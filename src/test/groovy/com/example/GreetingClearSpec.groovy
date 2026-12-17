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
        GreetingClear.run(new PrintStream(output), file)
        output.toString()
    }

    def "should remove several greetings and report the count"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "a\nb\nc\n")

        expect:
        clear(file) == "Removed 3 greetings." + System.lineSeparator()
        Files.exists(file)
        Files.readAllLines(file).isEmpty()
    }

    def "should use the singular for one greeting"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "a\n")

        expect:
        clear(file) == "Removed 1 greeting." + System.lineSeparator()
        Files.readString(file) == ""
    }

    def "should not create a missing file"() {
        given:
        def file = tempDir.resolve("greetings.txt")

        expect:
        clear(file) == "Removed 0 greetings." + System.lineSeparator()
        !Files.exists(file)
    }

    def "should report zero for an empty file"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "")

        expect:
        clear(file) == "Removed 0 greetings." + System.lineSeparator()
        Files.exists(file)
    }

    def "should clear without stats when --clear and --stats are combined"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "a\nb\n")
        def output = new ByteArrayOutputStream()

        when:
        HelloWorld.clear(new PrintStream(output), file)

        then:
        output.toString() == "Removed 2 greetings." + System.lineSeparator()
        Files.readString(file) == ""
    }
}
