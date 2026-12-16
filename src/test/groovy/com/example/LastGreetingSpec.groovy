package com.example

import spock.lang.Specification
import spock.lang.TempDir

import java.nio.file.Files
import java.nio.file.Path

class LastGreetingSpec extends Specification {

    @TempDir
    Path tempDir

    private String last(Path file) {
        def output = new ByteArrayOutputStream()
        HelloWorld.printLast(new PrintStream(output), file)
        output.toString()
    }

    def "prints only the last greeting and leaves the file unchanged"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        def content = "2026-01-01 10:00 Hello, World!\n2026-01-02 11:00 Hello, Alice!\n"
        Files.writeString(file, content)

        when:
        def result = last(file)

        then:
        result.contains("Hello, Alice!")
        !result.contains("Hello, World!")
        !result.contains("Greeting history:")
        !result.contains("This is greeting number")
        !result.contains("Save greeting to file?")
        Files.readString(file) == content
    }

    def "ignores trailing blank lines"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, "Hello, World!\nHello, Bob!\n\n  \n")

        expect:
        last(file).contains("Hello, Bob!")
    }

    def "reports nothing saved for a missing file without creating it"() {
        given:
        def file = tempDir.resolve("missing.txt")

        expect:
        last(file).trim() == "No greeting has been saved yet."
        !Files.exists(file)
    }

    def "reports nothing saved for empty and blank-only files"() {
        given:
        def file = tempDir.resolve("greetings.txt")
        Files.writeString(file, content)

        expect:
        last(file).trim() == "No greeting has been saved yet."

        where:
        content << ["", "\n  \n"]
    }
}
