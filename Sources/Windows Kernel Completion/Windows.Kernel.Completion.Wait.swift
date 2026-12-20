#if Socket && os(Windows)
    extension Windows.Kernel.Completion {

        public enum Wait {}
    }
#endif
