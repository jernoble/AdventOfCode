func readNonEmptyLine() -> String? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return line
    }
}

func waypointPosition(_ letter: Character) -> Int? {
    switch letter {
        case "r": return 0
        case "o": return 1
        case "y": return 2
        case "g": return 3
        case "b": return 4
        case "v": return 5
        default: return nil
    }
}

let elapsed = ContinuousClock().measure {
    guard let input = readNonEmptyLine() else { return }

    var counts = Array(repeating: 0, count: 6)

    for letter in input {
        guard let target = waypointPosition(letter) else { continue }
        counts[target] += 1
    }

    debugPrint(counts)

    var distance = counts.reduce(0, +) * 6

    counts.removeFirst()
    while counts.first == 0 { counts.removeFirst() }

    distance -= counts.count

    debugPrint(counts)

    print("Distance: \(distance)")
}

print("Elapsed Total: \(elapsed)")