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

func printMap(_ square: Set<Point>) {
    let width = square.map({ $0.x }).max() ?? 0
    let height = square.map({ $0.y }).max() ?? 0
    for y in 0...height {
        print(String((0...width).map { square.contains(Point(x:$0, y:y)) ? "#" : "." }))
    }
}

struct Point : Hashable, CustomStringConvertible {
    var x: Int
    var y: Int

    func move(_ distance: Distance) -> Point {
        return Point(x: x + distance.width, y: y + distance.height)
    }

    func distance(from: Point) -> Distance {
        return Distance(width:x - from.x, height:y - from.y)
    }

    var description: String {
        return "\(x),\(y)"
    }
}

struct Distance : Hashable {
    var width: Int
    var height: Int

    func rotate() -> Distance {
        return Distance(width:-height, height:width)
    }
}

func convertToPoints(map: [BitSet], minX: Int, maxX: Int, minY: Int, maxY: Int) -> Set<Point> {
    var points = Set<Point>()
    for (y, row) in map.enumerated() {
        guard y >= minY && y <= maxY else { continue }
        for x in row {
            guard x >= minX && x <= maxX else { continue }
            points.insert(Point(x: x, y: y))
        }
    }
    return points
}

func rotate(a: Point, b: Point) -> Set<Point>? {
    guard a.x != b.x || a.y != b.y else { return nil }

    let distance = a.distance(from:b).rotate()
    return Set<Point>([a, b, a.move(distance), b.move(distance)])
}

func countSquares(_ map: [BitSet]) -> Int {
    var count = 0
    let height = map.count
    let maxX = map.map({ $0.last ?? 0 }).max() ?? 0
    if height == 0 || maxX == 0 { return 0 }
    let maxY = height - 1

    let points = convertToPoints(map:map, minX:0, maxX:maxX, minY:0, maxY:maxY)
    for point in points {
        let checkPoints = convertToPoints(map:map, minX:point.x + 1, maxX:maxX, minY:0, maxY:point.y)
        for checkPoint in checkPoints {
            if point == checkPoint { continue }
            guard let possibleSquare = rotate(a:point, b:checkPoint) else { continue }
            if points.isSuperset(of:possibleSquare) { 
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