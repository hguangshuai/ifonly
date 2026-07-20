# IfOnly Market API

本地行情代理根据六位 A 股代码调用 AKShare，并向 iOS App 返回稳定、可替换的 JSON 格式。App 不直接抓取第三方网页，也不保存供应商密钥。

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r server/requirements-dev.txt
uvicorn app.main:app --app-dir server --reload
```

验证服务：

```bash
curl http://127.0.0.1:8000/health
curl 'http://127.0.0.1:8000/v1/stocks/600519/history?start=20240101&adjust=qfq'
```

交互接口文档位于 `http://127.0.0.1:8000/docs`。运行测试：

```bash
PYTHONPATH=server python -m pytest server/tests
```

AKShare 适合本地原型和接口验证，但不等同于商业数据再分发授权。公开发布 App 前，应确认上游许可或替换为已授权供应商。
