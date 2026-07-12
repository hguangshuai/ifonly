.PHONY: setup generate test clean

setup: generate

generate:
	@command -v xcodegen >/dev/null || (echo "请先安装 XcodeGen: brew install xcodegen" && exit 1)
	xcodegen generate

test:
	swift test

clean:
	rm -rf .build DerivedData IfOnly.xcodeproj

