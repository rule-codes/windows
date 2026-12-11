#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Delete {}
    }

    extension Windows.Kernel.File.Delete {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Delete.Error
    }

    extension Windows.Kernel.File.Delete {

        @inlinable
        public static func delete(
            _ path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.File.Delete.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Delete.delete(path)
        }
    }

#endif
