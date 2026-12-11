#if os(Windows)
    extension Windows.Kernel.Link.Symbolic {

        @frozen public enum Following: Sendable, Equatable {

            case followed

            case unfollowed
        }
    }

#endif
