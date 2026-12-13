#if Random && os(Windows)
    internal import Microsoft_Windows_32_Kernel_System
    public import Random

    extension Random {

        public static func fill(
            _ bytes: inout MutableRawSpan
        ) throws(Error) {
            try bytes.withUnsafeMutableBytes { (buffer: UnsafeMutableRawBufferPointer) throws(Error) in
                try unsafe Microsoft.Windows.`32`.Kernel.Random.bCryptGenRandom(buffer)
            }
        }
    }

#endif
