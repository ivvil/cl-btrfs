(cl:in-package #:cl-btrfs/test)

(def-suite* fs-tests)

(defparameter *fs-test-path* #P"/tmp/ethos-tests")
(ensure-directories-exist *fs-test-path*)



