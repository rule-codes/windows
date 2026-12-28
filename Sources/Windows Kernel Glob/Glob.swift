#if Glob && os(Windows)

    internal import ASCII
    internal import Byte
    public import Glob
    public import Path
    public import String
    internal import Microsoft_Windows_32_Kernel_File

    extension Glob {

        public static func match(
            pattern: Glob.Pattern,
            in directory: borrowing Path.Borrowed,
            options: Options = .init(),
            body: (Swift.String) -> Void
        ) throws(Error) {

            let text = unsafe Swift.String(
                decoding: UnsafeBufferPointer(start: directory.pointer, count: directory.count),
                as: UTF16.self
            )
            let root: Path
            do throws(Path.Error) {
                root = try Path(validating: text)
            } catch {
                if options.onError == .skip {
                    return
                }
                throw .notFound(path: text)
            }

            if options.ordering == .deterministic {
                var results: [Swift.String] = []
                try matchSegments(
                    pattern.segments,
                    root: root,
                    options: options
                ) { results.append($0) }
                results.sort()
                for result in results {
                    body(result)
                }
            } else {
                try matchSegments(
                    pattern.segments,
                    root: root,
                    options: options,
                    body: body
                )
            }
        }

        public static func match(
            include: [Pattern],
            excluding: [Pattern] = [],
            in directory: borrowing Path.Borrowed,
            options: Options = .init(),
            body: (Swift.String) -> Void
        ) throws(Error) {
            var allMatches: Set<Swift.String> = []

            for pattern in include {
                try match(pattern: pattern, in: directory, options: options) { path in
                    allMatches.insert(path)
                }
            }

            for pattern in excluding {
                try match(pattern: pattern, in: directory, options: options) { path in
                    allMatches.remove(path)
                }
            }

            if options.ordering == .deterministic {
                for result in allMatches.sorted() {
                    body(result)
                }
            } else {
                for result in allMatches {
                    body(result)
                }
            }
        }

        public static func match(
            pattern: Glob.Pattern,
            in directory: borrowing Path.Borrowed,
            options: Options = .init()
        ) throws(Error) -> [Swift.String] {
            var results: [Swift.String] = []
            try match(pattern: pattern, in: directory, options: options) { results.append($0) }
            return results
        }

        public static func match(
            include: [Pattern],
            excluding: [Pattern] = [],
            in directory: borrowing Path.Borrowed,
            options: Options = .init()
        ) throws(Error) -> [Swift.String] {
            var results: [Swift.String] = []
            try match(include: include, excluding: excluding, in: directory, options: options) {
                results.append($0)
            }
            return results
        }
    }

    extension Glob {

        private static func matchSegments(
            _ segments: [Segment],
            root: Path,
            options: Options,
            body: (Swift.String) -> Void
        ) throws(Error) {
            var steps: [Step] = [.match(segment: 0, path: root, depth: 0)]
            while let step = steps.popLast() {
                switch step {
                case .match(let index, let path, let depth):
                    guard index < segments.count else {
                        body(posix(path))
                        continue
                    }
                    switch segments[index] {
                    case .literal(let bytes):
                        if bytes.contains(ASCII.Code.nul.byte) { continue }
                        let next = appending(Swift.String(decoding: bytes, as: UTF8.self), to: path)
                        if Microsoft.Windows32.Kernel.File.exists(path: next) {
                            steps.append(.match(segment: index + 1, path: next, depth: depth))
                        }

                    case .pattern(let atoms):
                        for entry in try listDirectoryWithAttributes(path, options: options).reversed()
                        where matchAtoms(atoms, against: entry.name, options: options) {
                            steps.append(.match(segment: index + 1, path: appending(entry.name, to: path), depth: depth))
                        }

                    case .doubleStar:
                        if index + 1 < segments.count, segments[index + 1] == .doubleStar {
                            steps.append(.match(segment: index + 1, path: path, depth: depth))
                        } else {
                            steps.append(.descend(segment: index, path: path, depth: depth))
                            steps.append(.match(segment: index + 1, path: path, depth: depth))
                        }
                    }

                case .descend(let index, let path, let depth):
                    let entries = try listDirectoryWithAttributes(path, options: options)
                    if let limit = options.depth, depth >= Int(clamping: limit) { continue }
                    for entry in entries.reversed()
                    where isTraversableDirectory(
                        isDirectory: entry.isDirectory,
                        isReparsePoint: entry.isReparsePoint,
                        followSymlinks: options.followSymlinks
                    ) && !shouldSkipDotfile(entry.name, forDoubleStar: true, options: options) {
                        steps.append(.match(segment: index, path: appending(entry.name, to: path), depth: depth + 1))
                    }
                }
            }
        }

        private static func matchAtoms(
            _ atoms: [Atom],
            against name: Swift.String,
            options: Options
        ) -> Bool {
            if name.hasPrefix(".") && name != "." && name != ".." {
                switch options.dotfiles {
                case .never:
                    return false

                case .always:
                    break

                case .explicit:
                    guard let first = atoms.first else {
                        return false
                    }
                    switch first {
                    case .literal(let bytes) where bytes.first == ASCII.Code.period.byte:
                        break

                    default:
                        return false
                    }
                }
            }
            return matches(atoms, Self.scalars(of: name), options: options)
        }

        private static func scalars(of name: Swift.String) -> [Unicode.Scalar] {
            Array(name.unicodeScalars)
        }

        private static func matches(
            _ atoms: [Atom],
            _ scalars: [Unicode.Scalar],
            options: Options
        ) -> Bool {
            var atom = 0
            var scalar = 0
            var star: (atom: Int, scalar: Int)?
            while true {
                if atom < atoms.count {
                    if case .star = atoms[atom] {
                        atom += 1
                        star = (atom, scalar)
                        continue
                    }
                    if let count = length(of: atoms[atom], at: scalar, in: scalars, options: options) {
                        atom += 1
                        scalar += count
                        continue
                    }
                } else if scalar == scalars.count {
                    return true
                }
                guard let last = star, last.scalar < scalars.count else { return false }
                atom = last.atom
                scalar = last.scalar + 1
                star = (atom, scalar)
            }
        }

        private static func length(
            of atom: Atom,
            at start: Int,
            in scalars: [Unicode.Scalar],
            options: Options
        ) -> Int? {
            let rest = scalars[start...]
            switch atom {
            case .star:
                return 0

            case .question:
                return rest.isEmpty ? nil : 1

            case .literal(let bytes):
                let literal = Self.scalars(of: Swift.String(decoding: bytes, as: UTF8.self))
                let matched =
                    options.caseInsensitive
                    ? rest.starts(with: literal) { foldCase($0) == foldCase($1) }
                    : rest.starts(with: literal)
                return matched ? literal.count : nil

            case .scalar(let scalarClass):
                guard let first = rest.first else { return nil }
                return scalarClass.matches(options.caseInsensitive ? foldCase(first) : first) ? 1 : nil
            }
        }

        private static func foldCase(_ scalar: Unicode.Scalar) -> Unicode.Scalar {
            let value = scalar.value
            if value >= 0x41 && value <= 0x5A {
                return Unicode.Scalar(UInt8(truncatingIfNeeded: value + 0x20))
            }
            return scalar
        }

        private static func shouldSkipDotfile(
            _ name: Swift.String,
            forDoubleStar: Bool,
            options: Options
        ) -> Bool {
            guard name.hasPrefix(".") && name != "." && name != ".." else {
                return false
            }
            switch options.dotfiles {
            case .always:
                return false

            case .never:
                return true

            case .explicit:
                return forDoubleStar
            }
        }
    }

    extension Glob {

        private typealias DirectoryEntry = (
            name: Swift.String,
            isDirectory: Bool,
            isReparsePoint: Bool
        )

        private static func listDirectoryWithAttributes(
            _ path: Path,
            options: Options
        ) throws(Error) -> [DirectoryEntry] {
            let opened: Microsoft.Windows32.Kernel.File.Find.First
            do throws(Microsoft.Windows32.Kernel.File.Find.Error) {
                opened = try Microsoft.Windows32.Kernel.File.Find.first(in: path)
            } catch {
                if options.onError == .skip {
                    return []
                }
                throw mapFindError(error, path: path)
            }

            var handle = opened.first
            let firstEntry = opened.second
            var entries: [DirectoryEntry] = []

            if firstEntry.name != "." && firstEntry.name != ".." {
                entries.append((firstEntry.name, firstEntry.isDirectory, firstEntry.isReparsePoint))
            }

            while let entry = handle.next() {
                if entry.name != "." && entry.name != ".." {
                    entries.append((entry.name, entry.isDirectory, entry.isReparsePoint))
                }
            }

            return entries
        }

        private static func isTraversableDirectory(
            isDirectory: Bool,
            isReparsePoint: Bool,
            followSymlinks: Bool
        ) -> Bool {
            if !isDirectory { return false }
            if !followSymlinks && isReparsePoint { return false }
            return true
        }

        private static func appending(_ component: Swift.String, to base: Path) -> Path {
            let separator: Path.Char = 0x5C
            let units = Array(component.utf16)
            let suffix = Path(units.span)
            let ends = base.string.hasSuffix("\\")
            return Path.joining(base.view, separator: ends ? nil : separator, suffix.view)
        }

        private static func posix(_ path: Path) -> Swift.String {
            let text = path.string
            return text.hasPrefix("\\\\?\\") ? text : text.replacing("\\", with: "/")
        }
    }

    extension Glob {

        private static func mapFindError(
            _ error: Microsoft.Windows32.Kernel.File.Find.Error,
            path: Path
        ) -> Glob.Error {
            let path = posix(path)
            switch error {
            case .accessDenied:
                return .accessDenied(path: path)

            case .notFound:
                return .notFound(path: path)

            case .notDirectory:
                return .notDirectory(path: path)

            case .tooManyOpenFiles:
                return .io(path: path, category: .tooManyOpenFiles)

            case .nameTooLong:
                return .io(path: path, category: .nameTooLong)

            case .io:
                return .io(path: path, category: .read)
            }
        }
    }

#endif
