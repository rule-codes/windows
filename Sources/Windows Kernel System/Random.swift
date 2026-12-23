#if Random && os(Windows)
    internal import Microsoft_Windows_32_Kernel_System
    public import Random

    extension Random {

        public static func fill(
            _ bytes: inout MutableRawSpan
        ) throws(Error) {
            try Microsoft.Windows32.Kernel.Random.bCryptGenRandom(&bytes)
        }
    }

#endif
