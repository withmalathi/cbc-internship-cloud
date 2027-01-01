
# Day 3: How the Web Talks — HTTP

## Overview

This exercise focuses on understanding HTTP requests, response status codes, and analysing server access logs using Python.

The objective was to read an HTTP access log and extract useful information to understand how requests are handled by a web server.

## What I Built

A Python script (`http_codes.py`) that analyses an HTTP access log and:

- Counts requests for each HTTP status code.
- Calculates the success rate using 2xx and 3xx responses.
- Identifies the URL path with the highest number of 404 errors.
- Counts the HTTP methods used in the requests.

## What It Printed

The script successfully analysed 500 HTTP requests.

| Metric | Result |
|---|---:|
| Total requests | 500 |
| HTTP 200 | 394 |
| HTTP 201 | 24 |
| HTTP 301 | 22 |
| HTTP 404 | 31 |
| HTTP 500 | 15 |
| HTTP 503 | 14 |
| Success rate (2xx + 3xx) | 88.0% |
| Most frequent 404 path | `/courses` (7 requests) |
| GET requests | 362 |
| POST requests | 138 |

## What I Learned

- HTTP methods describe what the client wants to do with a resource.
- HTTP status codes help us understand how the server responds to requests.
- 2xx responses indicate success, while 3xx responses indicate redirection.
- 404 means the requested resource was not found.
- 503 means the service is temporarily unavailable.
- Python's `re` module can extract information from structured log entries.
- Python's `Counter` can help analyse request patterns and identify frequently occurring errors.
- Analysing access logs is useful when investigating application and server issues.

## Execution Output

![output](output_day3.png)

## How to Run

From the repository's `day-03` directory:

```bash
python3 http_codes.py
```

The script reads the access log from `../data/access.log`.

## Files

```text
day-03/
├── README.md
├── http_codes.py
├── notes.md
└── output_day3.png
```

## Key Takeaway

HTTP access logs provide useful information about application behaviour. With Python, we can automate log analysis, identify common errors, and understand request patterns without manually checking every log entry.
