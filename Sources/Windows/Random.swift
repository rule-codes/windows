#if os(Windows)
    internal import Microsoft_Windows_32_Kernel_System
#endif

#if os(Windows)

    extension Random {

        public static func fill(
            _ buffer: UnsafeMutableRawBufferPointer
        ) throws(Error) {
            try unsafe Microsoft.Windows.`32`.Kernel.Random.bCryptGenRandom(buffer)
        }
    }

#endif
