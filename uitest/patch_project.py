import sys

path = sys.argv[1]
text = open(path, encoding="utf-8").read()

# 1. Show the app's own Documents folder in the file picker, so the test PDF
#    can be picked without touching anything outside the temporary checkout.
if "UIFileSharingEnabled" not in text:
    text = text.replace(
        "        UILaunchScreen: {}",
        "        UIFileSharingEnabled: true\n"
        "        LSSupportsOpeningDocumentsInPlace: true\n"
        "        UILaunchScreen: {}",
        1,
    )

# 2. Add a UI test target and a scheme that runs it.
if "GooyaUITests" not in text:
    text = text.rstrip("\n") + """

  GooyaUITests:
    type: bundle.ui-testing
    platform: iOS
    sources:
      - UITests
    dependencies:
      - target: Gooya
    settings:
      base:
        PRODUCT_BUNDLE_IDENTIFIER: com.amiryhas.gooya.uitests
        TEST_TARGET_NAME: Gooya
        GENERATE_INFOPLIST_FILE: YES
        SWIFT_VERSION: "5.0"

schemes:
  GooyaUITest:
    build:
      targets:
        Gooya: all
        GooyaUITests: [test]
    test:
      config: Debug
      targets:
        - GooyaUITests
"""

open(path, "w", encoding="utf-8").write(text)
print("patched", path)
