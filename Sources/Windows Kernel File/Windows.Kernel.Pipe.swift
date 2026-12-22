#if os(Windows)

    extension Windows.Kernel {

        @frozen public enum Pipe {}
    }

    extension Windows.Kernel.Pipe {

        public typealias Descriptors = Microsoft.Windows32.Kernel.Pipe.Descriptors

        public typealias Error = Microsoft.Windows32.Kernel.Pipe.Error
    }

    extension Windows.Kernel.Pipe {

        public typealias Named = Microsoft.Windows32.Kernel.Pipe.Named
    }

    extension Windows.Kernel.Pipe {

        @inlinable
        public static func pipe() throws(Microsoft.Windows32.Kernel.Pipe.Error) -> Microsoft.Windows32.Kernel.Pipe.Descriptors {
            try Microsoft.Windows32.Kernel.Pipe.pipe()
        }
    }

#endif
