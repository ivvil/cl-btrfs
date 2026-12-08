(cl:in-package #:cl-btrfs/test)

(def-suite* logic-tests)


(test singal-ok-error
  (finishes (cl-btrfs::btrfs-expect-ok :ok)))

(test signal-other-error
  (signals btrfs-error (cl-btrfs::btrfs-expect-ok :not-btrfs)))


