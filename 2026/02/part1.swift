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
    var distance = 0;

    for letter in input {
        guard let target = waypointPosition(letter) else { continue }
        let position = distance % 6
        let steps = ((target - position - 1 + 6) % 6) + 1

        distance += steps
    }

    print("Distance: \(distance)")
}

print("Elapsed Total: \(elapsed)")