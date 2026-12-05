func readNonEmptyLine() -> [Character]? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return Array(line)
    }
}

let wildcard: Character = "?"
let colorMatchPredicate: (Character, Character) -> Bool = { a, b in
    a == wildcard || b == wildcard || a == b
}


func starts(_ test: ArraySlice<Character>, with: ArraySlice<Character>) -> Bool {
    guard with.count <= test.count else { return false }
    return test.starts(with:with, by:colorMatchPredicate)
}

func collapseWildcards(_ test: inout ArraySlice<Character>, with: ArraySlice<Character>) {
    for i in 0..<min(test.count, with.count) {
        if test[test.startIndex + i] == wildcard { test[test.startIndex + i] = with[with.startIndex + i] }
    }
}

func repeats(_ instructions: [Character], length: Int) -> Bool {
    var firstSegment = instructions.prefix(length)

    for index in stride(from:length, to:instructions.count, by:length) {
        let segment = instructions[index..<min(instructions.count, index+length)]

        guard starts(firstSegment, with:segment) else { return false }

        collapseWildcards(&firstSegment, with:segment)
    }

    return true;
}

func shortestSequenceOf(instructions: [Character]) -> Int {
    for index in 1..<instructions.count {
        if repeats(instructions, length:index) { return index }
    }

    return instructions.count;
}

let elapsed = ContinuousClock().measure {
    var score = 0;
    var barcode = Array<Character>();

    while true {
        guard let input = readNonEmptyLine() else { break }
        barcode.append(contentsOf:input)
    }

    score = shortestSequenceOf(instructions:barcode)

    print("Total: \(score)")
}

print("Elapsed Total: \(elapsed)")