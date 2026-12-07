#if os(Windows)
    public import Microsoft_Windows_32_Kernel_Lock
    public import Windows

    extension Windows.Kernel {

        public enum Lock: Sendable {}
    }

    extension Windows.Kernel.Lock {

        public typealias Error = Microsoft.Windows.`32`.Kernel.Lock.Error

        public typealias Range = Microsoft.Windows.`32`.Kernel.Lock.Range

        public typealias Kind = Microsoft.Windows.`32`.Kernel.Lock.Kind

        public typealias Acquire = Microsoft.Windows.`32`.Kernel.Lock.Acquire

        public typealias Token = Microsoft.Windows.`32`.Kernel.Lock.Token
    }

    extension Windows.Kernel.Lock {

        public static func lock(
            _ descriptor: borrowing Windows.Kernel.Descriptor,
            range: Range,
            kind: Kind
        ) throws(Error) {
            try Microsoft.Windows.`32`.Kernel.Lock.lock(descriptor, range: range, kind: kind)
        }

        public static func unlock(
            _ descriptor: borrowing Windows.Kernel.Descriptor,
            range: Range
        ) throws(Error) {
            try Microsoft.Windows.`32`.Kernel.Lock.unlock(descriptor, range: range)
        }
    }

#endif
