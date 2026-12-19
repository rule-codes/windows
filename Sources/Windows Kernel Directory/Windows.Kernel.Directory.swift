#if os(Windows)

    extension Windows.Kernel {

        @frozen public enum Directory: Sendable {}
    }

    extension Windows.Kernel.Directory {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Directory.Error
    }

    extension Windows.Kernel.Directory {

        @unsafe
        @inlinable
        public static func open(
            at path: UnsafePointer<Path.Char>
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Error) -> Microsoft.Windows.`32`.Kernel.Directory.Stream {
            try unsafe Microsoft.Windows.`32`.Kernel.Directory.open(at: path)
        }

        @inlinable
        public static func open(
            at path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Error) -> Microsoft.Windows.`32`.Kernel.Directory.Stream {
            try Microsoft.Windows.`32`.Kernel.Directory.open(at: path)
        }
    }

    extension Windows.Kernel.Directory {

        public typealias Entry = Microsoft.Windows.`32`.Kernel.Directory.Entry
    }

    extension Windows.Kernel.Directory {

        public typealias Stream = Microsoft.Windows.`32`.Kernel.Directory.Stream
    }

#endif
