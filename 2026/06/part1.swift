import Algorithms
import HashTreeCollections

func readNonEmptyLine() -> String? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return line
    }
}

struct Point : Hashable {
    var x: Int
    var y: Int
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

    let middleRow = grid[grid.count / 2]
    let middleLight = middleRow[middleRow.count / 2]

    print("Middle light: \(middleLight)")

}

print("Elapsed Total: \(elapsed)")