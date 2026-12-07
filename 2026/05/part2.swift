import Algorithms
import BitCollections
import Foundation

func readNonEmptyLine() -> String? {
    while true {
        guard let line = readLine() else { return nil }
        if line.isEmpty { continue }
        return line
    }
}

struct Button : CustomStringConvertible {
    enum Operation { case Append, Multiply, Divide, Replace, Octal, Backspace }
    var op: Operation
    var a: Int
    var b: Int

    var description: String {
        switch (op) {
        case Button.Operation.Append:
            return "[\(a)]"
        case Button.Operation.Multiply:
            return "[*\(a)]"
        case Button.Operation.Divide:
            return "[\\\(a)]"
        case Button.Operation.Replace:
            return "[\(a)->\(b)]"
        case Button.Operation.Octal:
            return "[oct]"
        case Button.Operation.Backspace:
            return "[bksp]"
        }
    }

    func push(input: Int) -> Int {
        switch (op) {
        case Operation.Append:
            guard input != 0 else { return a }
            return input * 10 + a
        case Operation.Multiply:
            return input * a
        case Operation.Divide:
            return input / a
        case Operation.Replace:
            return Int(String(input).replacing(String(a), with:String(b))) ?? 0
        case Operation.Octal:
            return Int(String(input, radix: 8)) ?? 0
        case Operation.Backspace:
            return input / 10
        }
    }
}

func parseButton(from: Substring) -> Button? {
    var input = from
    guard input.removeFirst() == "[" else { return nil }
    guard input.removeLast() == "]" else { return nil }
    if input.count == 0 { return nil }

    if input.first! == "*" {
        input.removeFirst()
        guard let a = Int(input) else { return nil }
        return Button(op: Button.Operation.Multiply, a:a, b:0)
    }

    if input.first! == "/" {
        input.removeFirst();
        guard let a = Int(input) else { return nil }
        return Button(op: Button.Operation.Divide, a:a, b:0)
    }

    if input == "oct" {
        return Button(op: Button.Operation.Octal, a:0, b:0)
    }

    if input == "bksp" {
        return Button(op: Button.Operation.Backspace, a:0, b:0)
    }

    if let arrowRange = input.range(of:"->") {
        let left = input[input.startIndex ..< arrowRange.lowerBound]
        let right = input[arrowRange.upperBound ..< input.endIndex]
        guard let a = Int(left) else { return nil }
        guard let b = Int(right) else { return nil }
        return Button(op: Button.Operation.Replace, a:a, b:b)
    }

    guard let number = Int(input) else { return nil }

    return Button(op: Button.Operation.Append, a:number, b:0);
}

func tokenize(input: String) -> Array<Button> {
    var buttons = Array<Button>()
    for component in input.split(separator:" ") {
        guard let button = parseButton(from:component) else { continue }
        buttons.append(button)
    }
    return buttons
}

func pushSequence(of: [Button]) -> Int {
    return of.reduce(0) { total, button in
        return button.push(input:total)
    }
}

func recursivelyCheck(buttons:[Button], totals:inout BitSet, start:Int) {
    for button in buttons {
        let next = button.push(input:start)
        guard next < 10000 else { continue }
        guard totals.insert(next).inserted else { continue }
        // print("\(next): \(button)")
        recursivelyCheck(buttons:buttons, totals:&totals, start:next)
    }
}

let elapsed = ContinuousClock().measure {
    guard let input = readNonEmptyLine() else { return }
    var buttons = tokenize(input:input)
    buttons.append(contentsOf:buttons)
    buttons.append(contentsOf:buttons)
    guard buttons.count > 0 else { return }

    var totals = BitSet([0])

    recursivelyCheck(buttons:buttons, totals:&totals, start:0)

    print("Sum: \(totals.reduce(0, +))")
}

print("Elapsed Total: \(elapsed)")