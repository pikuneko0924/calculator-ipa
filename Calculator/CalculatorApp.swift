import SwiftUI

@main
struct CalculatorApp: App {
    var body: some Scene {
        WindowGroup { ContentView() }
    }
}

enum Op: String { case add = "+", sub = "−", mul = "×", div = "÷" }

struct ContentView: View {
    @State private var display = "0"
    @State private var accumulator: Double? = nil
    @State private var pending: Op? = nil
    @State private var entering = false
    @State private var expression = ""

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 14) {
                Spacer()
                Text(expression.isEmpty ? " " : expression)
                    .font(.title3).foregroundStyle(.gray)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .lineLimit(1).minimumScaleFactor(0.5)
                Text(display)
                    .font(.system(size: 76, weight: .light))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .lineLimit(1).minimumScaleFactor(0.35)
                ForEach(rows, id: \.self) { row in
                    HStack(spacing: 14) {
                        ForEach(row, id: \.self) { key in
                            Button { tap(key) } label: {
                                Text(key)
                                    .font(.system(size: 30, weight: .medium))
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 76)
                                    .background(bg(key), in: RoundedRectangle(cornerRadius: 24))
                                    .foregroundStyle(fg(key))
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
    }

    let rows = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0", ".", "⌫", "="],
    ]

    func bg(_ k: String) -> Color {
        if ["÷", "×", "−", "+", "="].contains(k) { return .orange }
        if ["C", "±", "%"].contains(k) { return Color(white: 0.65) }
        return Color(white: 0.18)
    }
    func fg(_ k: String) -> Color {
        ["C", "±", "%"].contains(k) ? .black : .white
    }

    func fmt(_ v: Double) -> String {
        if !v.isFinite { return "エラー" }
        if v == v.rounded() && abs(v) < 1e15 { return String(Int64(v)) }
        var s = String(format: "%.10g", v)
        if s.contains("e") { s = String(format: "%.6g", v) }
        return s
    }

    func apply(_ a: Double, _ op: Op, _ b: Double) -> Double {
        switch op {
        case .add: return a + b
        case .sub: return a - b
        case .mul: return a * b
        case .div: return b == 0 ? .nan : a / b
        }
    }

    func tap(_ k: String) {
        switch k {
        case "C":
            display = "0"; accumulator = nil; pending = nil; entering = false; expression = ""
        case "⌫":
            if entering && display.count > 1 { display.removeLast() }
            else { display = "0"; entering = false }
        case "±":
            if display != "0" {
                display = display.hasPrefix("-") ? String(display.dropFirst()) : "-" + display
            }
        case "%":
            if let v = Double(display) { display = fmt(v / 100) }
        case "+", "−", "×", "÷":
            let op = Op(rawValue: k)!
            let v = Double(display) ?? 0
            if let acc = accumulator, let p = pending, entering {
                let r = apply(acc, p, v)
                accumulator = r; display = fmt(r)
            } else if accumulator == nil {
                accumulator = v
            }
            pending = op; entering = false
            expression = "\(fmt(accumulator ?? v)) \(k)"
        case "=":
            guard let acc = accumulator, let p = pending else { return }
            let v = Double(display) ?? 0
            let r = apply(acc, p, v)
            expression = "\(fmt(acc)) \(p.rawValue) \(fmt(v)) ="
            display = fmt(r)
            accumulator = nil; pending = nil; entering = false
        case ".":
            if !entering { display = "0."; entering = true }
            else if !display.contains(".") { display += "." }
        default:
            if !entering || display == "0" { display = k } else { display += k }
            entering = true
        }
    }
}
