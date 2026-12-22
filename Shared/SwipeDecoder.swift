import CoreGraphics
import Foundation

/// High-accuracy QuickPath-style offline swipe decoder combining:
/// 1. Start & end key anchoring
/// 2. Ordered subsequence matching against hovered keys
/// 3. Corner / inflection-point emphasis (where your thumb changes direction on a letter)
/// 4. Resampled path shape alignment + length ratio
/// 5. Word frequency & local user lexicon weighting
final class SwipeDecoder {
    private struct Candidate {
        let word: String
        let score: CGFloat
    }

    func decode(points rawPoints: [CGPoint], keyCenters: [Character: CGPoint]) -> [String] {
        guard rawPoints.count >= 2, !keyCenters.isEmpty else { return [] }

        let keySpacing = estimateKeySpacing(from: keyCenters)
        let pathLen = totalLength(of: rawPoints)
        guard pathLen >= keySpacing * 0.6 else { return [] }

        // 1. Clean & compress raw gesture path
        let resampled = resample(points: rawPoints, count: 32)
        guard let startPt = rawPoints.first, let endPt = rawPoints.last else { return [] }

        let startKey = nearestKey(to: startPt, in: keyCenters)
        let endKey = nearestKey(to: endPt, in: keyCenters)

        // 2. Build deduplicated sequence of keys touched along the path
        let touchedKeys = extractKeySequence(from: rawPoints, keyCenters: keyCenters)
        let cornerKeys = extractCornerKeys(from: rawPoints, keyCenters: keyCenters)

        // 3. Build candidate word pool (lexicon + user-learned words)
        let userWords = KeyMeSettings.shared.userLexicon
        var pool = KeyMeLexicon.words
        if !userWords.isEmpty {
            let existing = Set(pool)
            for key in userWords.keys where !existing.contains(key) {
                pool.append(key)
            }
        }

        var scored: [Candidate] = []
        scored.reserveCapacity(128)

        for word in pool {
            let len = word.count
            guard len >= 2 else { continue }
            let chars = Array(word)
            guard let firstChar = chars.first, let lastChar = chars.last,
                  firstChar.isASCII && firstChar.isLetter,
                  let firstPos = keyCenters[firstChar],
                  let lastPos = keyCenters[lastChar] else { continue }

            // Tight yet forgiving start & end anchors
            let startDist = distance(startPt, firstPos)
            let endDist = distance(endPt, lastPos)
            if startDist > keySpacing * 1.55 || endDist > keySpacing * 1.55 { continue }

            // Filter out words with letters missing from layout (e.g. apostrophes stripped during scoring)
            var idealPoints: [CGPoint] = []
            idealPoints.reserveCapacity(len)
            var normalizedChars: [Character] = []
            normalizedChars.reserveCapacity(len)

            for c in chars where c.isASCII && c.isLetter {
                if let p = keyCenters[c] {
                    if let prev = normalizedChars.last, prev == c { continue } // double-letter collapse
                    normalizedChars.append(c)
                    idealPoints.append(p)
                }
            }
            guard normalizedChars.count >= 2 else { continue }

            // A) Start/End anchor penalty + exact key bonus
            var score: CGFloat = (startDist + endDist) * 1.15
            if firstChar == startKey { score -= keySpacing * 0.55 }
            if lastChar == endKey { score -= keySpacing * 0.55 }

            // B) Ordered subsequence match bonus against actually hovered keys
            let subseqRatio = orderedSubsequenceScore(wordChars: normalizedChars, touched: touchedKeys)
            score -= subseqRatio * keySpacing * 1.2

            // C) Corner-key bonus (huge accuracy boost for QuickPath direction changes!)
            if !cornerKeys.isEmpty {
                let cornerSet = Set(normalizedChars)
                let matchedCorners = cornerKeys.filter { cornerSet.contains($0) }.count
                let ratio = CGFloat(matchedCorners) / CGFloat(cornerKeys.count)
                score -= ratio * keySpacing * 0.85
            }

            // D) Length consistency penalty
            let idealLen = totalLength(of: idealPoints)
            if idealLen > 1 {
                let ratio = abs(pathLen - idealLen) / max(pathLen, idealLen)
                score += ratio * keySpacing * 1.35
            }

            // E) Resampled shape alignment error (captures the overall gesture curve)
            let idealResampled = resample(points: idealPoints, count: 32)
            var shapeErr: CGFloat = 0
            for i in 0..<32 {
                shapeErr += distance(resampled[i], idealResampled[i])
            }
            shapeErr /= 32.0
            score += shapeErr * 1.1

            // F) Frequency & local personalization bias
            if let rank = KeyMeLexicon.wordRank[word] {
                score += log1p(CGFloat(rank)) * 2.2
            } else if let freq = userWords[word] {
                score -= min(CGFloat(freq) * 1.1, 12.0)
            } else {
                score += 18.0
            }

            // Slight penalty for extra letters not touched at all on very short swipes
            if pathLen < keySpacing * 3.0 && normalizedChars.count > touchedKeys.count + 2 {
                score += CGFloat(normalizedChars.count - touchedKeys.count) * 4.5
            }

            scored.append(Candidate(word: word, score: score))
        }

        // Deduplicate & return top 3
        var out: [String] = []
        var seen = Set<String>()
        for cand in scored.sorted(by: { $0.score < $1.score }) {
            if !seen.contains(cand.word) {
                seen.insert(cand.word)
                out.append(cand.word)
                if out.count >= 3 { break }
            }
        }
        return out
    }

    // MARK: - Key Extraction

    private func extractKeySequence(from points: [CGPoint], keyCenters: [Character: CGPoint]) -> [Character] {
        var seq: [Character] = []
        seq.reserveCapacity(points.count)
        for pt in points {
            if let key = nearestKey(to: pt, in: keyCenters), seq.last != key {
                seq.append(key)
            }
        }
        return seq
    }

    /// Finds interior keys where the swipe sharply turns (direction change > ~38°).
    private func extractCornerKeys(from points: [CGPoint], keyCenters: [Character: CGPoint]) -> [Character] {
        guard points.count >= 6 else { return [] }
        let step = max(2, points.count / 14)
        var corners: [Character] = []
        var i = step
        while i + step < points.count {
            let v1 = CGVector(dx: points[i].x - points[i - step].x, dy: points[i].y - points[i - step].y)
            let v2 = CGVector(dx: points[i + step].x - points[i].x, dy: points[i + step].y - points[i].y)
            let m1 = hypot(v1.dx, v1.dy)
            let m2 = hypot(v2.dx, v2.dy)
            if m1 > 4 && m2 > 4 {
                let cosAngle = (v1.dx * v2.dx + v1.dy * v2.dy) / (m1 * m2)
                if cosAngle < 0.78 { // > ~38 degree turn
                    if let key = nearestKey(to: points[i], in: keyCenters), corners.last != key {
                        corners.append(key)
                    }
                }
            }
            i += step
        }
        return corners
    }

    private func orderedSubsequenceScore(wordChars: [Character], touched: [Character]) -> CGFloat {
        guard !wordChars.isEmpty, !touched.isEmpty else { return 0 }
        var matched = 0
        var tIdx = 0
        for ch in wordChars {
            var found = false
            for j in tIdx..<touched.count {
                if touched[j] == ch {
                    matched += 1
                    tIdx = j + 1
                    found = true
                    break
                }
            }
            if !found {
                // Allow gentle penalty rather than aborting so skipped letters still match
                continue
            }
        }
        return CGFloat(matched) / CGFloat(wordChars.count)
    }

    // MARK: - Geometry Helpers

    private func nearestKey(to point: CGPoint, in centers: [Character: CGPoint]) -> Character? {
        var bestKey: Character?
        var bestDist = CGFloat.greatestFiniteMagnitude
        for (key, pos) in centers {
            let d = (point.x - pos.x) * (point.x - pos.x) + (point.y - pos.y) * (point.y - pos.y)
            if d < bestDist {
                bestDist = d
                bestKey = key
            }
        }
        return bestKey
    }

    private func estimateKeySpacing(from centers: [Character: CGPoint]) -> CGFloat {
        if let q = centers["q"], let w = centers["w"] {
            return max(distance(q, w), 26)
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
        result.reserveCapacity(count)

        var accumulated: CGFloat = 0
        var prev = points[0]
        var idx = 1

        while idx < points.count && result.count < count {
            let curr = points[idx]
            let d = distance(prev, curr)
            if d < 0.0001 {
                idx += 1
                continue
            }
            if accumulated + d >= step {
                let t = (step - accumulated) / d
                let nx = prev.x + t * (curr.x - prev.x)
                let ny = prev.y + t * (curr.y - prev.y)
                let newPt = CGPoint(x: nx, y: ny)
                result.append(newPt)
                prev = newPt
                accumulated = 0
            } else {
                accumulated += d
                prev = curr
                idx += 1
            }
        }

        while result.count < count, let last = points.last {
            result.append(last)
        }
        return result
    }
}
