#if os(Windows)

    extension Windows.Kernel {

        @frozen public enum IO {}
    }

    extension Windows.Kernel.IO {

        public typealias Blocking = Microsoft.Windows32.Kernel.IO.Blocking
    }

    extension Windows.Kernel.IO {

        public typealias Error = Microsoft.Windows32.Kernel.IO.Error
    }

#endif
