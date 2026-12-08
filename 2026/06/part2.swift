import Algorithms
import Foundation
import HashTreeCollections
import simd

func readNonEmptyLine() -> String? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return line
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

    func toCGPoint() -> CGPoint {
        return CGPoint(x:CGFloat(x), y:CGFloat(y))
    }

    var description: String {
        return "\(x),\(y)"
    }
}

struct Distance : Hashable, CustomStringConvertible {
    var width: Int
    var height: Int

    var description: String {
        return "\(width)x\(height)"
    }
}

typealias LightMap = TreeDictionary<Int, Set<Int>>

func parse(_ input:String, lights:inout LightMap) {
    guard let dashIndex = input.firstIndex(of:"-") else { return }
    guard let light = Int(input.prefix(upTo:dashIndex)) else { return }
    let connections = input.suffix(from:input.index(after:dashIndex)).split(separator:",").compactMap { Int($0) }

    for connection in connections {
        lights[light, default:Set<Int>()].insert(connection)
        lights[connection, default:Set<Int>()].insert(light)
    }
}

func findPathToCorner(fromLight:Int, lastLight:Int?, map:LightMap) -> Array<Int>? {
    guard let fromConnections = map[fromLight] else { return nil }

    for connection in fromConnections {
        guard connection != lastLight else { continue }
        guard let nextConnections = map[connection] else { continue }
        if nextConnections.count == 3 {
            guard let subPath = findPathToCorner(fromLight:connection, lastLight:fromLight, map:map) else { continue }
            return [connection] + subPath
        }
        if nextConnections.count == 2 {
            return [connection]
        }
    }

    return nil
}

func findPathAdjacentTo(path:Array<Int>, map:LightMap, seen:inout Set<Int>) -> Array<Int>?
{
    var adjacentPath = Array<Int>()
    for light in path {
        guard let connections = map[light] else { return nil }
        for connection in connections {
            guard !seen.contains(connection) else { continue }
            adjacentPath.append(connection)
            seen.insert(connection)
            break
        }
    }
    guard adjacentPath.count != 0 else { return nil }
    return adjacentPath
}

func deriveAffineTransform(source:(Point, Point, Point), dest:(Point, Point, Point)) -> AffineTransform? {

    let (s0, s1, s2) = source
    let (d0, d1, d2) = dest

    // Create two 3x3 matrices of the points:
    let sourceMatrix = simd_double3x3(rows: [
        SIMD3(Double(s0.x), Double(s0.y), 1.0),
        SIMD3(Double(s1.x), Double(s1.y), 1.0),
        SIMD3(Double(s2.x), Double(s2.y), 1.0)
    ])

    let destMatrix = simd_double3x3(rows: [
        SIMD3(Double(d0.x), Double(d0.y), 1.0),
        SIMD3(Double(d1.x), Double(d1.y), 1.0),
        SIMD3(Double(d2.x), Double(d2.y), 1.0)
    ])

    // Use SIMD to generate the inverse affine transfarm:
    let M = sourceMatrix.inverse * destMatrix

    return AffineTransform(
        m11: CGFloat(M[0, 0]),
        m12: CGFloat(M[1, 0]),
        m21: CGFloat(M[0, 1]),
        m22: CGFloat(M[1, 1]),
        tX:  CGFloat(M[0, 2]),
        tY:  CGFloat(M[1, 2])
    )
}

let elapsed = ContinuousClock().measure {
    var lights = LightMap()

    while let line = readLine() {
        parse(line, lights:&lights)
    }

    let corners = lights.filter { $0.value.count == 2 }
    guard corners.count == 4 else { print("Non-rectangular net; exiting"); return }

    let firstCorner = corners.first!
    guard firstCorner.value.count == 2 else { print("Found a corner with less than two connections"); return }
    let edges = Array(firstCorner.value)

    guard var firstPath = findPathToCorner(fromLight:edges.first!, lastLight:firstCorner.key, map:lights) else { return }
    firstPath = [firstCorner.key, edges.first!] + firstPath

    // Build a two-dimensional array from the connection list
    var seenLights = Set<Int>(firstPath)
    var grid = [firstPath]
    var nextPath = firstPath

    while(true) {
        guard let adjacentPath = findPathAdjacentTo(path:nextPath, map:lights, seen:&seenLights) else { break }
        grid.append(adjacentPath)
        nextPath = adjacentPath
    }

    var locationMap = TreeDictionary<Int, Point>()
    for (y, row) in grid.enumerated() {
        for (x, light) in row.enumerated() {
            locationMap[light] = Point(x:x, y:y)
        }
    }

    let dest1 = Point(x:47, y:30)
    let dest2 = Point(x:29, y:59)
    let dest3 = Point(x:56, y:35)

    guard let point1 = locationMap[1] else { return }
    guard let point2 = locationMap[2] else { return }
    guard let point3 = locationMap[3] else { return }

    guard let transform = deriveAffineTransform(source:(point1, point2, point3), dest:(dest1, dest2, dest3)) else { return }

    guard let src2026 = locationMap[2026] else { return }
    print("S2026 * M = \(transform.transform(src2026.toCGPoint()))")
}

print("Elapsed Total: \(elapsed)")