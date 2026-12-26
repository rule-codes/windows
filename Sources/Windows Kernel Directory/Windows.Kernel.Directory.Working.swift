#if os(Windows)
    public import String

    extension Windows.Kernel.Directory {

        public enum Working: Sendable {}
    }

    extension Windows.Kernel.Directory.Working {

        public typealias Error = Microsoft.Windows32.Kernel.Directory.Working.Error
    }

    extension Windows.Kernel.Directory.Working {

        @inlinable
        @unsafe
        public static func current(
            into buffer: UnsafeMutableBufferPointer<Path.Char>
        ) throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> Cardinal {
            var units = unsafe MutableSpan(_unsafeElements: buffer)
            return try Microsoft.Windows32.Kernel.Directory.Working.current(into: &units)
        }

        @inlinable
        public static func current<R: ~Copyable>(
            bytes body: (Swift.Span<Path.Char>) -> R
        ) throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> R {
            try Microsoft.Windows32.Kernel.Directory.Working.withCurrentBytes(body)
        }

        @inlinable
        public static func current<R: ~Copyable>(
            string body: (borrowing String::String.Borrowed) -> R
        ) throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> R {
            try Microsoft.Windows32.Kernel.Directory.Working.withCurrent(body)
        }

        @inlinable
        public static func current() throws(Microsoft.Windows32.Kernel.Directory.Working.Error) -> String::String {
            try Microsoft.Windows32.Kernel.Directory.Working.current()
        }
    }

#endif
