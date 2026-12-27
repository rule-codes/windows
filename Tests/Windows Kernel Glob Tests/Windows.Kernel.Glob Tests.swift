#if Glob && os(Windows)

    import WinSDK
    import Testing

    import Glob

    import Path

    @testable import Windows_Kernel_Glob

    extension Glob {
        enum Test {
            @Suite struct Unit {}
            @Suite struct `Edge Case` {}
            @Suite struct Integration {}
            @Suite(.serialized) struct Performance {}
        }
    }

    private func withWideString<R>(
        _ string: String,
        _ body: (UnsafePointer<WCHAR>) -> R
    ) -> R {
        var utf16 = Array(string.utf16)
        utf16.append(0)
        return utf16.withUnsafeBufferPointer { buffer in
            unsafe buffer.baseAddress!.withMemoryRebound(to: WCHAR.self, capacity: buffer.count) {
                wcharPtr in
                unsafe body(wcharPtr)
            }
        }
    }

    private func stringFromWideChars(_ buffer: UnsafePointer<WCHAR>, maxLength: Int) -> String {
        var length = 0
        while unsafe length < maxLength && buffer[length] != 0 {
            length += 1
        }
        let wcharBuffer = unsafe UnsafeBufferPointer(start: buffer, count: length)
        return unsafe String(decoding: wcharBuffer, as: UTF16.self)
    }

    private func removeDirectoryRecursively(_ path: String) {
        let winPath = path.replacing("/", with: "\\")
        let searchPath = winPath + "\\*"
        var findData = WIN32_FIND_DATAW()

        let handle = unsafe withWideString(searchPath) { wpath in
            unsafe FindFirstFileW(wpath, &findData)
        }

        guard unsafe handle != INVALID_HANDLE_VALUE else { return }
        defer { unsafe FindClose(handle) }

        repeat {
            let name = withUnsafePointer(to: &findData.cFileName) { ptr in
                unsafe ptr.withMemoryRebound(to: WCHAR.self, capacity: 260) { wcharPtr in
                    unsafe stringFromWideChars(wcharPtr, maxLength: 260)
                }
            }

            if name == "." || name == ".." { continue }

            let fullPath = winPath + "\\" + name
            let isDirectory = (findData.dwFileAttributes & DWORD(FILE_ATTRIBUTE_DIRECTORY)) != 0

            if isDirectory {
                removeDirectoryRecursively(fullPath)
            } else {
                unsafe withWideString(fullPath) { wpath in
                    _ = unsafe DeleteFileW(wpath)
                }
            }
        } while unsafe FindNextFileW(handle, &findData)

        unsafe withWideString(winPath) { wpath in
            _ = unsafe RemoveDirectoryW(wpath)
        }
    }

    private func parentDirectory(of path: String) -> String {
        var components = path.split(separator: "/", omittingEmptySubsequences: false)
        if components.count > 1 {
            components.removeLast()
        }
        return components.joined(separator: "/")
    }

    extension Glob.Test {

        enum Failure<Body: Swift.Error>: Swift.Error {
            case directory(Glob.Error)
            case body(Body)
        }

        static func withTemporaryDirectory<Body: Swift.Error>(
            _ body: (borrowing Path.Borrowed, _ string: Swift.String) throws(Body) -> Void
        ) throws(Failure<Body>) {

            var tempPathBuffer = [WCHAR](repeating: 0, count: Int(MAX_PATH) + 1)
            let tempPathLen = unsafe GetTempPathW(DWORD(tempPathBuffer.count), &tempPathBuffer)
            guard tempPathLen > 0 else {
                throw .directory(Glob.Error.io(path: "temp", category: .other))
            }
            let tempPath = unsafe stringFromWideChars(tempPathBuffer, maxLength: Int(tempPathLen))

            let pid = GetCurrentProcessId()
            let ticks = GetTickCount64()
            let unique = UInt64.random(in: .min ... .max)
            let testDir = tempPath + "glob-test-\(pid)-\(ticks)-\(unique)"
            let winTestDir = testDir.replacing("/", with: "\\")

            let created = unsafe withWideString(winTestDir) { wpath in
                unsafe CreateDirectoryW(wpath, nil)
            }
            guard created else {
                throw .directory(Glob.Error.io(path: testDir, category: .other))
            }

            defer {
                removeDirectoryRecursively(testDir)
            }

            let posixPath = testDir.replacing("\\", with: "/")
            do throws(Path.String.Error<Body>) {
                try Path.String.Scope()(posixPath) { (dir: borrowing Path.Borrowed) throws(Body) in
                    try body(dir, posixPath)
                }
            } catch {
                switch error {
                case .body(let failure):
                    throw .body(failure)

                case .conversion:
                    throw .directory(Glob.Error.io(path: posixPath, category: .other))
                }
            }
        }

        static func createTestFiles(in directory: Swift.String) {
            let files = [
                "file1.txt",
                "file2.txt",
                "file3.md",
                ".hidden.txt",
                "src/main.swift",
                "src/test.swift",
                "src/util.swift",
                "docs/readme.md",
                "docs/guide.md",
                ".config/settings.json",
            ]

            for file in files {
                let fullPath = directory + "/" + file
                let winPath = fullPath.replacing("/", with: "\\")
                let dirPath = parentDirectory(of: fullPath).replacing("/", with: "\\")

                unsafe withWideString(dirPath) { wpath in
                    _ = unsafe CreateDirectoryW(wpath, nil)
                }

                let handle = unsafe withWideString(winPath) { wpath in
                    unsafe CreateFileW(
                        wpath,
                        DWORD(GENERIC_WRITE),
                        0,
                        nil,
                        DWORD(CREATE_NEW),
                        DWORD(FILE_ATTRIBUTE_NORMAL),
                        nil
                    )
                }
                if unsafe handle != INVALID_HANDLE_VALUE {
                    unsafe CloseHandle(handle)
                }
            }
        }
    }

    extension Glob.Test.Unit {
        @Test
        func `Match simple wildcard pattern`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("*.txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 2)
                #expect(results.contains(dirString + "/file1.txt"))
                #expect(results.contains(dirString + "/file2.txt"))
            }
        }

        @Test
        func `Match question mark wildcard`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("file?.txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 2)
                #expect(results.contains(dirString + "/file1.txt"))
                #expect(results.contains(dirString + "/file2.txt"))
            }
        }

        @Test
        func `Match literal pattern`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("file1.txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 1)
                #expect(results.contains(dirString + "/file1.txt"))
            }
        }

        @Test
        func `Match with path segments`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("src/*.swift")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dirString + "/src/main.swift"))
                #expect(results.contains(dirString + "/src/test.swift"))
                #expect(results.contains(dirString + "/src/util.swift"))
            }
        }

        @Test
        func `Match returns empty for no matches`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("*.xyz")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.isEmpty)
            }
        }
    }

    extension Glob.Test.Unit {
        @Test
        func `Match double star recursive`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("**/*.swift")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dirString + "/src/main.swift"))
                #expect(results.contains(dirString + "/src/test.swift"))
                #expect(results.contains(dirString + "/src/util.swift"))
            }
        }

        @Test
        func `Match double star finds all md files`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("**/*.md")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dirString + "/file3.md"))
                #expect(results.contains(dirString + "/docs/readme.md"))
                #expect(results.contains(dirString + "/docs/guide.md"))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test
        func `Match character class`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("file[12].txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 2)
                #expect(results.contains(dirString + "/file1.txt"))
                #expect(results.contains(dirString + "/file2.txt"))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test
        func `Dotfiles explicit policy excludes hidden files`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(dotfiles: .explicit)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.count == 2)
                #expect(!results.contains(dirString + "/.hidden.txt"))
            }
        }

        @Test
        func `Dotfiles always policy includes hidden files`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(dotfiles: .always)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.count == 3)
                #expect(results.contains(dirString + "/.hidden.txt"))
            }
        }

        @Test
        func `Dotfiles never policy excludes hidden files`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern(".*")
                let options = Glob.Options(dotfiles: .never)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.isEmpty)
            }
        }

        @Test
        func `Explicit dotfile pattern matches hidden files`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern(".*.txt")
                let options = Glob.Options(dotfiles: .explicit)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.count == 1)
                #expect(results.contains(dirString + "/.hidden.txt"))
            }
        }

        @Test
        func `Deterministic ordering sorts results`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(ordering: .deterministic)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results == results.sorted())
            }
        }

        @Test
        func `Case insensitive matching`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in

                let upperPath = dirString + "/FILE.TXT"
                let winPath = upperPath.replacing("/", with: "\\")
                let handle = unsafe withWideString(winPath) { wpath in
                    unsafe CreateFileW(
                        wpath,
                        DWORD(GENERIC_WRITE),
                        0,
                        nil,
                        DWORD(CREATE_NEW),
                        DWORD(FILE_ATTRIBUTE_NORMAL),
                        nil
                    )
                }
                if unsafe handle != INVALID_HANDLE_VALUE {
                    unsafe CloseHandle(handle)
                }

                let pattern = try Glob.Pattern("*.txt")
                let options = Glob.Options(caseInsensitive: true)
                let results = try Glob.match(pattern: pattern, in: dir, options: options)

                #expect(results.contains(upperPath))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test
        func `Match with exclusion pattern`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let include = [try Glob.Pattern("*.txt")]
                let exclude = [try Glob.Pattern("file1.txt")]
                let results = try Glob.match(
                    include: include,
                    excluding: exclude,
                    in: dir
                )

                #expect(results.count == 1)
                #expect(results.contains(dirString + "/file2.txt"))
                #expect(!results.contains(dirString + "/file1.txt"))
            }
        }

        @Test
        func `Match with multiple include patterns`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let include = [
                    try Glob.Pattern("*.txt"),
                    try Glob.Pattern("*.md"),
                ]
                let results = try Glob.match(include: include, in: dir)

                #expect(results.count == 3)
                #expect(results.contains(dirString + "/file1.txt"))
                #expect(results.contains(dirString + "/file2.txt"))
                #expect(results.contains(dirString + "/file3.md"))
            }
        }
    }

    extension Glob.Test.Unit {
        @Test
        func `Match non-existent directory throws notFound`() throws {
            let pattern = try Glob.Pattern("*.txt")

            try Path.String.Scope()("C:/nonexistent/path/that/does/not/exist") {
                (dir: borrowing Path.Borrowed) in
                do throws(Glob.Error) {
                    _ = try Glob.match(pattern: pattern, in: dir)
                    Issue.record("expected Glob.match to throw Glob.Error")
                } catch {

                    _ = error
                }
            }
        }

        @Test
        func `Match with skip error policy continues on error`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("**/*.txt")
                let options = Glob.Options(onError: .skip)

                let results = try Glob.match(pattern: pattern, in: dir, options: options)
                #expect(results.count >= 2)
            }
        }
    }

    extension Glob.Test.`Edge Case` {
        @Test
        func `A pattern of many stars matches as one star does`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern(String(repeating: "*", count: 200_000) + ".txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results == [dirString + "/file1.txt", dirString + "/file2.txt"])
            }
        }

        @Test
        func `A pattern of many double stars gives each file once`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern(String(repeating: "**/", count: 100_000) + "*.md")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(
                    results == [
                        dirString + "/docs/guide.md", dirString + "/docs/readme.md", dirString + "/file3.md",
                    ]
                )
            }
        }

        @Test
        func `Match empty pattern`() throws {
            try Glob.Test.withTemporaryDirectory { dir, _ in
                let pattern = try Glob.Pattern("")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count == 1)
            }
        }

        @Test
        func `Match pattern with only star`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("*")
                let results = try Glob.match(pattern: pattern, in: dir)

                #expect(results.count >= 4)
            }
        }
    }

    extension Glob.Test.Unit {
        @Test
        func `Path normalization outputs forward slashes`() throws {
            try Glob.Test.withTemporaryDirectory { dir, dirString in
                Glob.Test.createTestFiles(in: dirString)

                let pattern = try Glob.Pattern("*.txt")
                let results = try Glob.match(pattern: pattern, in: dir)

                for path in results {
                    #expect(!path.contains("\\"), "Path should use forward slashes: \(path)")
                }
            }
        }
    }

#endif
