#if Socket && os(Windows)
    extension Windows.Kernel.Completion {

        public enum Error: Swift.Error, Sendable, Equatable, Hashable {

            case platform(Error::Error.Code)

            case submissionQueueFull

            case invalidDescriptor

            case unsupportedPlatform
        }
    }
#endif
