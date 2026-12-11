#if os(Windows)

    extension Windows.Kernel.File {

        @frozen public enum Open {}
    }

    extension Windows.Kernel.File.Open {

        public typealias Error = Microsoft.Windows.`32`.Kernel.File.Open.Error

        public typealias Mode = Microsoft.Windows.`32`.Kernel.File.Open.Mode

        public typealias Options = Microsoft.Windows.`32`.Kernel.File.Open.Options
    }

    extension Windows.Kernel.File.Open {

        public static func open(
            path: borrowing Path.Borrowed,
            mode: Microsoft.Windows.`32`.Kernel.File.Open.Mode,
            permissions: Microsoft.Windows.`32`.Kernel.File.Permissions,
            options: Microsoft.Windows.`32`.Kernel.File.Open.Options
        ) throws(Microsoft.Windows.`32`.Kernel.File.Open.Error) -> Microsoft.Windows.`32`.Kernel.Descriptor {
            try Microsoft.Windows.`32`.Kernel.File.Open.open(
                path: path,
                mode: mode,
                permissions: permissions,
                options: options
            )
        }
    }

#endif
