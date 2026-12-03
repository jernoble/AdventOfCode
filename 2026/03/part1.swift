import Algorithms
import BitCollections

func readNonEmptyLine() -> String? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return line
    }
}

func readMap() -> [BitSet]? {
    var map = [BitSet]();
    while true {
        guard let line = readNonEmptyLine() else { break }
        map.append(BitSet(line.enumerated().compactMap { index, char in char == "#" ? index : nil }))
    }
    return map;
}

func printMap(_ map: [BitSet]) {
    let width = map.map({ $0.last ?? 0 }).max() ?? 0
    for row in map {
        print(String((0...width).map { row.contains($0) ? "#" : "." }))
    }
}

func countSquares(_ map: [BitSet]) -> Int {
    var count = 0
    for y1 in map.indices {
        let row = map[y1]
        for pair in row.combinations(ofCount: 2) {
            let distance = pair.last! - pair.first!
            let y2 = y1 + distance
            guard map.indices.contains(y2) else { continue }

            if map[y2].isSuperset(of:pair) {
                count += 1
            }
        }
    }
    return count
}

let elapsed = ContinuousClock().measure {
    guard let map = readMap() else { return }
    print("Count: \(countSquares(map))")
}

print("Elapsed Total: \(elapsed)")