#if os(Windows)
    public import Microsoft_Windows_32_Kernel_Lock
    public import Windows

    extension Windows.Kernel.Lock {

        public enum Immediate: Sendable {}
    }

    extension Windows.Kernel.Lock.Immediate {

        public static func lock(
            _ descriptor: borrowing Windows.Kernel.Descriptor,
            range: Windows.Kernel.Lock.Range,
            kind: Windows.Kernel.Lock.Kind
        ) throws(Windows.Kernel.Lock.Error) {
            try Microsoft.Windows.`32`.Kernel.Lock.Immediate.lock(descriptor, range: range, kind: kind)
        }
    }

#endif
