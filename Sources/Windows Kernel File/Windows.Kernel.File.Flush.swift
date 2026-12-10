#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Flush {}
    }

    extension Windows.Kernel.File.Flush {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Flush.Error
    }

    extension Windows.Kernel.File.Flush {

        @inlinable
        public static func flush(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Flush.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Flush.flush(descriptor)
        }
    }

    extension Windows.Kernel.File.Flush {

        @inlinable
        public static func directory(
            path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.File.Flush.Error) {
            _ = path
        }
    }

#endif
