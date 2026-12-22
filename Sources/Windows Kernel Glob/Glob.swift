#if Glob && os(Windows)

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
                    segmentIndex: 0,
                    currentPath: root,
                    options: options
                ) { results.append($0) }
                results.sort()
                for result in results {
                    body(result)
                }
            } else {
                try matchSegments(
                    pattern.segments,
                    segmentIndex: 0,
                    currentPath: root,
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
            segmentIndex: Int,
            currentPath: Path,
            depth: Int = 0,
            options: Options,
            body: (Swift.String) -> Void
        ) throws(Error) {
            if let limit = options.depth, depth > Int(clamping: limit) {
                return
            }
            guard segmentIndex < segments.count else {
                body(posix(currentPath))
                return
            }
            let segment = segments[segmentIndex]
            switch segment {
            case .literal(let bytes):
                let name = Swift.String(decoding: bytes, as: UTF8.self)
                let nextPath = appending(name, to: currentPath)
                if !bytes.contains(0), Microsoft.Windows.`32`.Kernel.File.exists(path: nextPath) {
                    try matchSegments(
                        segments,
                        segmentIndex: segmentIndex + 1,
                        currentPath: nextPath,
                        depth: depth,
                        options: options,
                        body: body
                    )
                }

            case .pattern(let atoms):
                let entries = try listDirectoryWithAttributes(currentPath, options: options)
                for entry in entries {
                    if matchAtoms(atoms, against: entry.name, options: options) {
                        let nextPath = appending(entry.name, to: currentPath)
                        try matchSegments(
                            segments,
                            segmentIndex: segmentIndex + 1,
                            currentPath: nextPath,
                            depth: depth,
                            options: options,
                            body: body
                        )
                    }
                }

            case .doubleStar:

                try matchSegments(
                    segments,
                    segmentIndex: segmentIndex + 1,
                    currentPath: currentPath,
                    depth: depth,
                    options: options,
                    body: body
                )

                let entries = try listDirectoryWithAttributes(currentPath, options: options)
                for entry in entries {
                    let nextPath = appending(entry.name, to: currentPath)
                    if isTraversableDirectory(
                        isDirectory: entry.isDirectory,
                        isReparsePoint: entry.isReparsePoint,
                        followSymlinks: options.followSymlinks
                    ) {
                        if shouldSkipDotfile(entry.name, forDoubleStar: true, options: options) {
                            continue
                        }
                        try matchSegments(
                            segments,
                            segmentIndex: segmentIndex,
                            currentPath: nextPath,
                            depth: depth + 1,
                            options: options,
                            body: body
                        )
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
                    case .literal(let bytes) where !bytes.isEmpty && bytes[0] == 0x2E:
                        break

                    default:
                        return false
                    }
                }
            }
            let scalars = Self.scalars(of: name)
            return matchAtomsRecursive(
                atoms,
                atomIndex: 0,
                scalars: scalars,
                scalarIndex: 0,
                options: options
            )
        }

        private static func scalars(of name: Swift.String) -> [Unicode.Scalar] {
            Array(name.unicodeScalars)
        }

        private static func matchAtomsRecursive(
            _ atoms: [Atom],
            atomIndex: Int,
            scalars: [Unicode.Scalar],
            scalarIndex: Int,
            options: Options
        ) -> Bool {
            if atomIndex >= atoms.count {
                return scalarIndex >= scalars.count
            }
            let atom = atoms[atomIndex]
            switch atom {
            case .literal(let bytes):
                let literalString = Swift.String(decoding: bytes, as: UTF8.self)
                let literalScalars = Self.scalars(of: literalString)
                for (i, literal) in literalScalars.enumerated() {
                    let idx = scalarIndex + i
                    guard idx < scalars.count else { return false }
                    if options.caseInsensitive {
                        let a = foldCase(scalars[idx])
                        let b = foldCase(literal)
                        if a != b { return false }
                    } else {
                        if scalars[idx] != literal { return false }
                    }
                }
                return matchAtomsRecursive(
                    atoms,
                    atomIndex: atomIndex + 1,
                    scalars: scalars,
                    scalarIndex: scalarIndex + literalScalars.count,
                    options: options
                )

            case .question:
                guard scalarIndex < scalars.count else { return false }
                return matchAtomsRecursive(
                    atoms,
                    atomIndex: atomIndex + 1,
                    scalars: scalars,
                    scalarIndex: scalarIndex + 1,
                    options: options
                )

            case .star:
                return (scalarIndex...scalars.count).contains { split in
                    matchAtomsRecursive(
                        atoms,
                        atomIndex: atomIndex + 1,
                        scalars: scalars,
                        scalarIndex: split,
                        options: options
                    )
                }

            case .scalar(let scalarClass):
                guard scalarIndex < scalars.count else { return false }
                let scalar = scalars[scalarIndex]
                let testScalar = options.caseInsensitive ? foldCase(scalar) : scalar
                if scalarClass.matches(testScalar) {
                    return matchAtomsRecursive(
                        atoms,
                        atomIndex: atomIndex + 1,
                        scalars: scalars,
                        scalarIndex: scalarIndex + 1,
                        options: options
                    )
                }
                return false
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
            let opened: Microsoft.Windows.`32`.Kernel.File.Find.First
            do throws(Microsoft.Windows.`32`.Kernel.File.Find.Error) {
                opened = try Microsoft.Windows.`32`.Kernel.File.Find.first(in: path)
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
            _ error: Microsoft.Windows.`32`.Kernel.File.Find.Error,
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
