#if os(Windows)

    extension Windows.Kernel.Directory {

        @frozen public enum Remove: Sendable {}
    }

    extension Windows.Kernel.Directory.Remove {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Directory.Remove.Error
    }

    extension Windows.Kernel.Directory.Remove {

        @inlinable
        public static func remove(
            _ path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.Directory.Remove.Error) {
            try Microsoft.Windows.`32`.Kernel.Directory.Remove.remove(path)
        }
    }

#endif
