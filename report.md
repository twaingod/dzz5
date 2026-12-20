# отчёт по ДЗ 5 8баллов

Тихоньких Артём Юрьевич
## 4.localhost

Создал виртуальное окружение и установил зависимости из starter/requirements.txt.


```bash
.venv/bin/python starter/server.py --host 127.0.0.1 --port 8000
```

Отправил четыре запроса initialize, notifications/initialized, tools/list, tools/call. Команды сохранены в requests.sh.


```bash
#!/usr/bin/env bash
set -eu
curl -sS -i --max-time 10 http://127.0.0.1:8000/mcp -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' --data '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-11-25","capabilities":{},"clientInfo":{"name":"artem","version":"1.0"}}}'
echo
curl -sS -i --max-time 10 http://127.0.0.1:8000/mcp -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' -H 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","method":"notifications/initialized"}'
echo
curl -sS -i --max-time 10 http://127.0.0.1:8000/mcp -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' -H 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}'
echo
curl -sS -i --max-time 10 http://127.0.0.1:8000/mcp -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' -H 'MCP-Protocol-Version: 2025-11-25' --data '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"ping","arguments":{}}}'
echo
```

Ответы сервера:


```text
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:08 GMT
server: uvicorn
content-type: application/json
content-length: 275

{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "capabilities": {
      "prompts": {
        "listChanged": false
      },
      "resources": {
        "listChanged": false,
        "subscribe": false
      },
      "tools": {
        "listChanged": false
      }
    },
    "protocolVersion": "2025-11-25",
    "serverInfo": {
      "name": "Клубное расписание",
      "version": "0.1.0"
    }
  }
}
HTTP/1.1 202 Accepted
date: Sun, 20 Dec 2026 13:50:08 GMT
server: uvicorn
content-type: application/json
content-length: 0


HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:08 GMT
server: uvicorn
content-type: application/json
content-length: 334

{
  "jsonrpc": "2.0",
  "id": 2,
  "result": {
    "tools": [
      {
        "description": "Проверить связь с сервером",
        "inputSchema": {
          "properties": {},
          "type": "object",
          "title": "pingArguments"
        },
        "name": "ping",
        "outputSchema": {
          "properties": {
            "result": {
              "title": "Result",
              "type": "string"
            }
          },
          "required": [
            "result"
          ],
          "type": "object",
          "title": "pingOutput"
        }
      }
    ]
  }
}
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:08 GMT
server: uvicorn
content-type: application/json
content-length: 131

{
  "jsonrpc": "2.0",
  "id": 3,
  "result": {
    "content": [
      {
        "text": "pong",
        "type": "text"
      }
    ],
    "isError": false,
    "structuredContent": {
      "result": "pong"
    }
  }
}
```

На уведомление пришёл HTTP 202 с content-length: 0, без тела ответа. У ping в inputSchema пустой properties и нет обязательных полей, поэтому я передал arguments: {}. В результате получил pong.

## 6. Поиск аудитории на localhost

В tools.py перебираю записи SCHEDULE и сравниваю club_id без изменения регистра. Если нашёл совпадение, возвращаю room. Иначе возвращаю «Клуб не найден». В server.py импортировал функцию и зарегистрировал её через mcp.tool().

Запустил тесты starter:


```bash
../.venv/bin/python -m unittest discover -s tests -v
```


```text
test_all_clubs (test_lookup.LookupTests.test_all_clubs) ... ok
test_lookup_is_case_sensitive (test_lookup.LookupTests.test_lookup_is_case_sensitive) ... ok
test_unknown_club (test_lookup.LookupTests.test_unknown_club) ... ok
test_ping (test_ping.PingTests.test_ping) ... ok

----------------------------------------------------------------------
Ran 4 tests in 0.000s

OK
```

После перезапуска сервера повторил requests.sh и выполнил lookup.sh:


```bash
#!/usr/bin/env bash
set -eu
for club in orbit ORBIT; do
    echo "club_id=$club"
    curl -sS -i --max-time 10 http://127.0.0.1:8000/mcp \
        -H 'Content-Type: application/json' \
        -H 'Accept: application/json, text/event-stream' \
        -H 'MCP-Protocol-Version: 2025-11-25' \
        --data "{\"jsonrpc\":\"2.0\",\"id\":4,\"method\":\"tools/call\",\"params\":{\"name\":\"lookup_club_room\",\"arguments\":{\"club_id\":\"$club\"}}}"
    echo
done
```

Список инструментов и результаты локальных запросов:


```text
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:39 GMT
server: uvicorn
content-type: application/json
content-length: 275

{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "capabilities": {
      "prompts": {
        "listChanged": false
      },
      "resources": {
        "listChanged": false,
        "subscribe": false
      },
      "tools": {
        "listChanged": false
      }
    },
    "protocolVersion": "2025-11-25",
    "serverInfo": {
      "name": "Клубное расписание",
      "version": "0.1.0"
    }
  }
}
HTTP/1.1 202 Accepted
date: Sun, 20 Dec 2026 13:50:39 GMT
server: uvicorn
content-type: application/json
content-length: 0


HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:39 GMT
server: uvicorn
content-type: application/json
content-length: 767

{
  "jsonrpc": "2.0",
  "id": 2,
  "result": {
    "tools": [
      {
        "description": "Проверить связь с сервером",
        "inputSchema": {
          "properties": {},
          "type": "object",
          "title": "pingArguments"
        },
        "name": "ping",
        "outputSchema": {
          "properties": {
            "result": {
              "title": "Result",
              "type": "string"
            }
          },
          "required": [
            "result"
          ],
          "type": "object",
          "title": "pingOutput"
        }
      },
      {
        "description": "Найти аудиторию клуба по точному идентификатору",
        "inputSchema": {
          "properties": {
            "club_id": {
              "title": "Club Id",
              "type": "string"
            }
          },
          "required": [
            "club_id"
          ],
          "type": "object",
          "title": "lookup_club_roomArguments"
        },
        "name": "lookup_club_room",
        "outputSchema": {
          "properties": {
            "result": {
              "title": "Result",
              "type": "string"
            }
          },
          "required": [
            "result"
          ],
          "type": "object",
          "title": "lookup_club_roomOutput"
        }
      }
    ]
  }
}
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:39 GMT
server: uvicorn
content-type: application/json
content-length: 131

{
  "jsonrpc": "2.0",
  "id": 3,
  "result": {
    "content": [
      {
        "text": "pong",
        "type": "text"
      }
    ],
    "isError": false,
    "structuredContent": {
      "result": "pong"
    }
  }
}
club_id=orbit
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:39 GMT
server: uvicorn
content-type: application/json
content-length: 135

{
  "jsonrpc": "2.0",
  "id": 4,
  "result": {
    "content": [
      {
        "text": "Б-204",
        "type": "text"
      }
    ],
    "isError": false,
    "structuredContent": {
      "result": "Б-204"
    }
  }
}
club_id=ORBIT
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:50:39 GMT
server: uvicorn
content-type: application/json
content-length: 175

{
  "jsonrpc": "2.0",
  "id": 4,
  "result": {
    "content": [
      {
        "text": "Клуб не найден",
        "type": "text"
      }
    ],
    "isError": false,
    "structuredContent": {
      "result": "Клуб не найден"
    }
  }
}
```

В списке есть ping и lookup_club_room. Для поиска inputSchema требует строку club_id. Вызов с orbit вернул Б-204, с ORBIT вернул «Клуб не найден». У обоих isError равен false.

## 8. Контейнер

использовал Docker Desktop

Мой Dockerfile:


```dockerfile
FROM python:3.14-slim
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY server.py tools.py schedule.json ./
CMD ["python", "server.py", "--host", "0.0.0.0", "--port", "8000"]
```
```bash
docker build -t clubs starter
docker run -d --name clubs -p 127.0.0.1:8000:8000 clubs
docker ps --filter name=clubs
bash requests.sh
bash lookup.sh
```

В контейнере сервер слушает 0.0.0.0:8000. На ноутбуке порт опубликован только на 127.0.0.1. Полный вывод сборки сохранён в evidence/build.txt. Ниже один сеанс проверки контейнера.


```text
$ docker ps --filter name=clubs
CONTAINER ID   IMAGE     COMMAND                  CREATED        STATUS        PORTS                      NAMES
65e16427907e   clubs     "python server.py --…"   1 second ago   Up 1 second   127.0.0.1:8000->8000/tcp   clubs
$ bash requests.sh
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:51:00 GMT
server: uvicorn
content-type: application/json
content-length: 275

{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "capabilities": {
      "prompts": {
        "listChanged": false
      },
      "resources": {
        "listChanged": false,
        "subscribe": false
      },
      "tools": {
        "listChanged": false
      }
    },
    "protocolVersion": "2025-11-25",
    "serverInfo": {
      "name": "Клубное расписание",
      "version": "0.1.0"
    }
  }
}
HTTP/1.1 202 Accepted
date: Sun, 20 Dec 2026 13:51:00 GMT
server: uvicorn
content-type: application/json
content-length: 0


HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:51:00 GMT
server: uvicorn
content-type: application/json
content-length: 767

{
  "jsonrpc": "2.0",
  "id": 2,
  "result": {
    "tools": [
      {
        "description": "Проверить связь с сервером",
        "inputSchema": {
          "properties": {},
          "type": "object",
          "title": "pingArguments"
        },
        "name": "ping",
        "outputSchema": {
          "properties": {
            "result": {
              "title": "Result",
              "type": "string"
            }
          },
          "required": [
            "result"
          ],
          "type": "object",
          "title": "pingOutput"
        }
      },
      {
        "description": "Найти аудиторию клуба по точному идентификатору",
        "inputSchema": {
          "properties": {
            "club_id": {
              "title": "Club Id",
              "type": "string"
            }
          },
          "required": [
            "club_id"
          ],
          "type": "object",
          "title": "lookup_club_roomArguments"
        },
        "name": "lookup_club_room",
        "outputSchema": {
          "properties": {
            "result": {
              "title": "Result",
              "type": "string"
            }
          },
          "required": [
            "result"
          ],
          "type": "object",
          "title": "lookup_club_roomOutput"
        }
      }
    ]
  }
}
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:51:00 GMT
server: uvicorn
content-type: application/json
content-length: 131

{
  "jsonrpc": "2.0",
  "id": 3,
  "result": {
    "content": [
      {
        "text": "pong",
        "type": "text"
      }
    ],
    "isError": false,
    "structuredContent": {
      "result": "pong"
    }
  }
}
$ bash lookup.sh
club_id=orbit
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:51:00 GMT
server: uvicorn
content-type: application/json
content-length: 135

{
  "jsonrpc": "2.0",
  "id": 4,
  "result": {
    "content": [
      {
        "text": "Б-204",
        "type": "text"
      }
    ],
    "isError": false,
    "structuredContent": {
      "result": "Б-204"
    }
  }
}
club_id=ORBIT
HTTP/1.1 200 OK
date: Sun, 20 Dec 2026 13:51:00 GMT
server: uvicorn
content-type: application/json
content-length: 175

{
  "jsonrpc": "2.0",
  "id": 4,
  "result": {
    "content": [
      {
        "text": "Клуб не найден",
        "type": "text"
      }
    ],
    "isError": false,
    "structuredContent": {
      "result": "Клуб не найден"
    }
  }
}
```

После проверки остановил контейнер. Код находится в starter/, команды запросов и исходные логи приложены рядом с отчётом.
