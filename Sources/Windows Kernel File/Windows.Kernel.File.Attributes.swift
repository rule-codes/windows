#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Attributes {}
    }

    extension Windows.Kernel.File.Attributes {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Attributes.Error
    }

    extension Windows.Kernel.File.Attributes {

        public typealias Extended = Microsoft.Windows.`32`.Kernel.File.Attributes.Extended
    }

    extension Windows.Kernel.File.Attributes {

        @inlinable
        public static func set(
            _ permissions: Microsoft.Windows.`32`.Kernel.File.Permissions,
            at path: borrowing Path.Borrowed
        ) throws(Microsoft.Windows.`32`.Kernel.File.Attributes.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Attributes.set(permissions, at: path)
        }

        @inlinable
        public static func set(
            _ permissions: Microsoft.Windows.`32`.Kernel.File.Permissions,
            on descriptor: borrowing Microsoft.Windows.`32`.Kernel.Descriptor
        ) throws(Microsoft.Windows.`32`.Kernel.File.Attributes.Error) {
            try Microsoft.Windows.`32`.Kernel.File.Attributes.set(permissions, on: descriptor)
        }
    }

#endif
