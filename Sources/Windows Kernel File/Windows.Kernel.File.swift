#if os(Windows)

    extension Windows.Kernel.File {

        public typealias Delta = Microsoft.Windows.`32`.Kernel.File.Delta
    }

    extension Windows.Kernel.File {

        public typealias Descriptor = Microsoft.Windows.`32`.Kernel.Descriptor
    }

    extension Windows.Kernel.File {

        public typealias Offset = Microsoft.Windows.`32`.Kernel.File.Offset
    }

    extension Windows.Kernel.File {

        public typealias Permissions = Microsoft.Windows.`32`.Kernel.File.Permissions
    }

    extension Windows.Kernel.File {

        public typealias Size = Microsoft.Windows.`32`.Kernel.File.Size
    }

    extension Windows.Kernel.File {

        public typealias Stats = Microsoft.Windows.`32`.Kernel.File.Stats
    }

    extension Windows.Kernel.File {

        public typealias System = Microsoft.Windows.`32`.Kernel.File.System
    }

#endif
