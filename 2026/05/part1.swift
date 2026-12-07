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

func push(button: Button, input: Int) -> Int {
    switch (button.op) {
    case Button.Operation.Append:
        guard input != 0 else { return button.a }
        return input * 10 + button.a
    case Button.Operation.Multiply:
        return input * button.a
    case Button.Operation.Divide:
        return input / button.a
    case Button.Operation.Replace:
        return Int(String(input).replacing(String(button.a), with:String(button.b))) ?? 0
    case Button.Operation.Octal:
        return Int(String(input, radix: 8)) ?? 0
    case Button.Operation.Backspace:
        return input / 10
    }
}

func pushSequence(of: [Button]) -> Int {
    return of.reduce(0) { total, button in
        return push(button:button, input:total)
    }
}

let elapsed = ContinuousClock().measure {
    guard let input = readNonEmptyLine() else { return }
    var buttons = tokenize(input:input)
    buttons.append(contentsOf:buttons)
    buttons.append(contentsOf:buttons)
    guard buttons.count > 0 else { return }

    var totals = BitSet([0])

    for permutations in buttons.permutations(ofCount: 1...3) {
        let total = pushSequence(of:permutations)
        guard totals.insert(total).inserted else { continue }
        print("\(total): \(permutations)")
    }

    print("Sum: \(totals.reduce(0, +))")
}

print("Elapsed Total: \(elapsed)")