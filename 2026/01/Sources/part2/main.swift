import HashTreeCollections

func readNonEmptyLine() -> String? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return line
    }
}

let elapsed = ContinuousClock().measure {
    var counts = TreeDictionary<Int, Int>()

    while true {
        guard let line = readNonEmptyLine() else { break }
        guard let value = Int(line) else { break }
        counts[value, default: 0] += 1
    }

    let invertedPairs = counts.map { ($0.value, $0.key) }
    let sortedByValue = invertedPairs.sorted { $0.0 > $1.0 }

    let topThree = sortedByValue.suffix(3).map(\.1)

    print("Total: \(topThree.reduce(1, *))")
}

print("Elapsed Total: \(elapsed)")