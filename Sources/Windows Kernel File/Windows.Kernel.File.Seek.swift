#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Seek {}
    }

    extension Windows.Kernel.File.Seek {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Seek.Error

        public typealias Whence = Microsoft.Windows.`32`.Kernel.File.Seek.Whence
    }

    extension Windows.Kernel.File.Seek {

        @discardableResult
        @inlinable
        public static func seek(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor,
            offset: Int64,
            whence: Microsoft.Windows.`32`.Kernel.File.Seek.Whence
        ) throws(Microsoft.Windows.`32`.Kernel.File.Seek.Error) -> Int64 {
            try Microsoft.Windows.`32`.Kernel.File.Seek.seek(descriptor, offset: offset, whence: whence)
        }

        @inlinable
        public static func tell(
            _ descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Seek.Error) -> Int64 {
            try Microsoft.Windows.`32`.Kernel.File.Seek.tell(descriptor)
        }
    }

#endif
