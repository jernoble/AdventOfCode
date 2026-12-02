import HashTreeCollections
import HeapModule

func readNonEmptyLine() -> String? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return line
    }
}

struct CountedItem: Comparable {
    let value: Int
    let count: Int

    static func < (lhs: CountedItem, rhs: CountedItem) -> Bool {
        lhs.count < rhs.count
    }
}

let elapsed = ContinuousClock().measure {
    var counts = TreeDictionary<Int, Int>()

    while true {
        guard let line = readNonEmptyLine() else { break }
        guard let value = Int(line) else { break }
        counts[value, default: 0] += 1
    }

    var topThree = Heap<CountedItem>()
    topThree.reserveCapacity(3)
    for (value, count) in counts {
        let item = CountedItem(value:value, count:count)
        guard topThree.count >= 3 else { topThree.insert(item); continue }
        guard item > topThree.min! else { continue }
        topThree.replaceMin(with:item)
    }

    print("Total: \(topThree.unordered.map(\.value).reduce(1, *))")
}

print("Elapsed Total: \(elapsed)")