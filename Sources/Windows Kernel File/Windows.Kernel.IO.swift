#if os(Windows)

    extension Windows.Kernel {

        @frozen public enum IO {}
    }

    extension Windows.Kernel.IO {

        public typealias Blocking = Microsoft.Windows.`32`.Kernel.IO.Blocking
    }

    extension Windows.Kernel.IO {

        public typealias Error = Microsoft.Windows.`32`.Kernel.IO.Error
    }

#endif
