"""욕설 필터 서버리스 함수 (Google Cloud Run functions, HTTP 트리거).

요청:  POST {"title": "...", "content": "..."}
응답:  {"title": "...", "content": "...", "filtered": true|false}

백엔드 서버가 호출하므로 브라우저용 CORS 헤더는 필요 없다.
"""
import os
import re

import functions_framework

DEFAULT_WORDS = "바보,멍청이,stupid,idiot"
BANNED = [w.strip() for w in os.getenv("BANNED_WORDS", DEFAULT_WORDS).split(",") if w.strip()]
PATTERN = re.compile("|".join(re.escape(w) for w in sorted(BANNED, key=len, reverse=True)), re.IGNORECASE)


def mask(text: str) -> str:
    return PATTERN.sub(lambda m: "*" * len(m.group()), text)


def filter_payload(data: dict) -> dict:
    title, content = str(data.get("title", "")), str(data.get("content", ""))
    new_title, new_content = mask(title), mask(content)
    return {
        "title": new_title,
        "content": new_content,
        "filtered": (new_title, new_content) != (title, content),
    }


@functions_framework.http
def filter_post(request):
    if request.method != "POST":
        return {"error": "POST 로 title, content 를 보내세요"}, 405
    data = request.get_json(silent=True)
    if not isinstance(data, dict):
        return {"error": "invalid JSON"}, 400
    result = filter_payload(data)
    print(f"filter: filtered={result['filtered']}")  # Cloud Run 로그에서 호출 확인용
    return result


# 콘솔 기본 예제의 진입점 이름. 진입점 칸을 못 바꿔도 동작하도록 같은 함수를 연결해 둔다.
hello_http = filter_post
