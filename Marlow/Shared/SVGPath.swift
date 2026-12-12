import SwiftUI

extension Path {
    /// A path from SVG path data. Handles the absolute commands the Marlow drawings use (M, L, H, V, C, Z),
    /// including a command's numbers running on into repeats of it.
    init(svg data: String) {
        self.init()
        var numbers: [CGFloat] = []
        var command: Character?
        var current = CGPoint.zero
        var start = CGPoint.zero

        func flush() {
            guard let c = command else { return }
            var n = numbers[...]
            func take(_ k: Int) -> [CGFloat]? {
                guard n.count >= k else { return nil }
                defer { n = n.dropFirst(k) }
                return Array(n.prefix(k))
            }
            switch c {
            case "M":
                if let p = take(2) { current = CGPoint(x: p[0], y: p[1]); start = current; move(to: current) }
                while let p = take(2) { current = CGPoint(x: p[0], y: p[1]); addLine(to: current) }
            case "L":
                while let p = take(2) { current = CGPoint(x: p[0], y: p[1]); addLine(to: current) }
            case "H":
                while let p = take(1) { current.x = p[0]; addLine(to: current) }
            case "V":
                while let p = take(1) { current.y = p[0]; addLine(to: current) }
            case "C":
                while let p = take(6) {
                    current = CGPoint(x: p[4], y: p[5])
                    addCurve(to: current, control1: CGPoint(x: p[0], y: p[1]), control2: CGPoint(x: p[2], y: p[3]))
                }
            case "Z", "z":
                closeSubpath(); current = start
            default:
                assertionFailure("Unsupported SVG path command \(c)")
            }
            numbers.removeAll(keepingCapacity: true)
        }

        var token = ""
        func endNumber() {
            if let v = Double(token) { numbers.append(CGFloat(v)) }
            token = ""
        }
        for ch in data {
            if ch.isLetter && ch != "e" && ch != "E" {
                endNumber(); flush(); command = ch
            } else if ch == "-" && !token.isEmpty && token.last != "e" && token.last != "E" {
                endNumber(); token = "-"
            } else if ch == "." && token.contains(".") {
                endNumber(); token = "."
            } else if ch == " " || ch == "," || ch == "\n" {
                endNumber()
            } else {
                token.append(ch)
            }
        }
        endNumber(); flush()
    }
}
