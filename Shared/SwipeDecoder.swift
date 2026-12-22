import CoreGraphics
import Foundation

/// Geometry-based offline glide/swipe decoder using key centers, start/end anchors, and path proximity.
final class SwipeDecoder {
    struct Candidate {
        let word: String
        let score: CGFloat
    }

    func decode(points: [CGPoint], keyCenters: [Character: CGPoint]) -> [String] {
        guard points.count >= 2, !keyCenters.isEmpty else { return [] }
        let resampled = resample(points: points, count: 28)
        guard let startPt = resampled.first, let endPt = resampled.last else { return [] }

        let startKey = nearestKey(to: startPt, in: keyCenters)
        let endKey = nearestKey(to: endPt, in: keyCenters)
        let pathLen = totalLength(of: points)

        // Infer rough average key spacing from the layout
        let keyWidth = estimateKeyWidth(from: keyCenters)

        let userWords = KeyMeSettings.shared.userLexicon
        var pool: [String] = Array(Set(KeyMeLexicon.words + Array(userWords.keys)))
        pool = pool.filter { $0.count >= 2 && $0.allSatisfy { $0.isASCII && $0.isLetter } }

        var scored: [Candidate] = []
        scored.reserveCapacity(64)

        for word in pool {
            let chars = Array(word.lowercased())
            guard let firstChar = chars.first, let lastChar = chars.last,
                  let firstPos = keyCenters[firstChar], let lastPos = keyCenters[lastChar] else { continue }

            // Start & end anchor gate (generous to feel forgiving)
            let startDist = distance(startPt, firstPos)
            let endDist = distance(endPt, lastPos)
            if startDist > keyWidth * 1.9 || endDist > keyWidth * 1.9 { continue }

            // Exact anchor bonus
            var penalty: CGFloat = (startDist + endDist) * 1.35
            if firstChar == startKey { penalty -= keyWidth * 0.35 }
            if lastChar == endKey { penalty -= keyWidth * 0.35 }

            // Expected path length heuristic
            var idealPoints: [CGPoint] = []
            idealPoints.reserveCapacity(chars.count)
            for c in chars {
                if let p = keyCenters[c] {
                    if let last = idealPoints.last, distance(last, p) < 1 {
                        continue // collapse repeated adjacent keys
                    }
                    idealPoints.append(p)
                }
            }
            guard !idealPoints.isEmpty else { continue }

            let idealLen = totalLength(of: idealPoints)
            penalty += abs(pathLen - idealLen) * 0.25

            // Ordered point-to-path alignment error
            let idealResampled = resample(points: idealPoints, count: 28)
            var shapeErr: CGFloat = 0
            for i in 0..<28 {
                shapeErr += distance(resampled[i], idealResampled[i])
            }
            shapeErr /= 28.0
            penalty += shapeErr * 1.25

            // Slight preference for more frequent words
            if let rank = KeyMeLexicon.wordRank[word] {
                penalty += CGFloat(rank) * 0.04
            } else if let freq = userWords[word] {
                penalty -= min(CGFloat(freq) * 0.6, 8.0)
            } else {
                penalty += 14.0
            }

            scored.append(Candidate(word: word, score: penalty))
        }

        return scored
            .sorted { $0.score < $1.score }
            .prefix(3)
            .map { $0.word }
    }

    private func nearestKey(to point: CGPoint, in centers: [Character: CGPoint]) -> Character? {
        centers.min { distance(point, $0.value) < distance(point, $1.value) }?.key
    }

    private func estimateKeyWidth(from centers: [Character: CGPoint]) -> CGFloat {
        if let q = centers["q"], let w = centers["w"] {
            return max(distance(q, w), 24)
        }
        return 36
    }

    private func distance(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        hypot(a.x - b.x, a.y - b.y)
    }

    private func totalLength(of points: [CGPoint]) -> CGFloat {
        guard points.count >= 2 else { return 0 }
        var total: CGFloat = 0
        for i in 1..<points.count {
            total += distance(points[i - 1], points[i])
        }
        return total
    }

    private func resample(points: [CGPoint], count: Int) -> [CGPoint] {
        guard count > 1, !points.isEmpty else { return points }
        if points.count == 1 { return Array(repeating: points[0], count: count) }

        let len = totalLength(of: points)
        guard len > 0.001 else { return Array(repeating: points[0], count: count) }

        let step = len / CGFloat(count - 1)
        var result: [CGPoint] = [points[0]]
        var accumulated: CGFloat = 0
        var work = points
        var i = 1

        while i < work.count && result.count < count {
            let d = distance(work[i - 1], work[i])
            if accumulated + d >= step {
                let t = (step - accumulated) / max(d, 0.0001)
                let nx = work[i - 1].x + t * (work[i].x - work[i - 1].x)
                let ny = work[i - 1].y + t * (work[i].y - work[i - 1].y)
                let newPt = CGPoint(x: nx, y: ny)
                result.append(newPt)
                work.insert(newPt, at: i)
                accumulated = 0
            } else {
                accumulated += d
            }
            i += 1
        }

        while result.count < count, let last = points.last {
            result.append(last)
        }
        return result
    }
}
