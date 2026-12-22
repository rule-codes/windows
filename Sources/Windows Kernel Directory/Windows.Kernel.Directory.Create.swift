#if os(Windows)

    extension Windows.Kernel.Directory {

        @frozen public enum Create: Sendable {}
    }

    extension Windows.Kernel.Directory.Create {

        public typealias Error = Microsoft.Windows32.Kernel.Directory.Create.Error
    }

    extension Windows.Kernel.Directory.Create {

        @inlinable
        public static func create(
            _ path: borrowing Path.Borrowed,
            permissions: Microsoft.Windows32.Kernel.File.Permissions = .standardDirectory
        ) throws(Microsoft.Windows32.Kernel.Directory.Create.Error) {
            try Microsoft.Windows32.Kernel.Directory.Create.create(path, permissions: permissions)
        }
    }

#endif
