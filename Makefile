.PHONY: setup generate test server-setup server-test server-run clean

setup: generate

generate:
	@command -v xcodegen >/dev/null || (echo "请先安装 XcodeGen: brew install xcodegen" && exit 1)
	xcodegen generate

test:
	swift test

server-setup:
	python3 -m venv .venv
	.venv/bin/python -m pip install -r server/requirements-dev.txt

server-test:
	PYTHONPATH=server .venv/bin/python -m pytest server/tests

server-run:
	.venv/bin/uvicorn app.main:app --app-dir server --reload

clean:
	rm -rf .build DerivedData IfOnly.xcodeproj
