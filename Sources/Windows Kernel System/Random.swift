#if os(Windows)
    internal import Microsoft_Windows_32_Kernel_System
    public import Random

    extension Random {

        // swift-linter:disable:next unsafe pointer in public signature
        // REASON: the caller's raw buffer, as the system's random source fills it.
        public static func fill(
            _ buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) {
            try unsafe Microsoft.Windows.`32`.Kernel.Random.bCryptGenRandom(buffer)
        }
    }

#endif
