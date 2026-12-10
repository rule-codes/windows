#if os(Windows)

    extension Windows.Kernel.Directory {

        @frozen public enum Working: Sendable {}
    }

    extension Windows.Kernel.Directory.Working {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Directory.Working.Error
    }

    extension Windows.Kernel.Directory.Working {

        @inlinable
        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's buffer, as the system call fills it; the closure forms below need no pointer.
        public static func current(
            into buffer: UnsafeMutableBufferPointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> Cardinal {
            try unsafe Microsoft.Windows.`32`.Kernel.Directory.Working.current(into: buffer)
        }

        @inlinable
        public static func current<R: ~Copyable>(
            bytes body: (Swift.Span<Path.Char>) -> R
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> R {
            try Microsoft.Windows.`32`.Kernel.Directory.Working.withCurrentBytes(body)
        }

        @inlinable
        public static func current<R: ~Copyable>(
            string body: (borrowing String::String.Borrowed) -> R
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> R {
            try Microsoft.Windows.`32`.Kernel.Directory.Working.withCurrent(body)
        }

        @inlinable
        public static func current() throws(Microsoft.Windows.`32`.Kernel.Directory.Working.Error) -> String::String {
            try Microsoft.Windows.`32`.Kernel.Directory.Working.current()
        }
    }

#endif
