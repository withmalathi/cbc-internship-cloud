
# Day 3: How the Web Talks — HTTP

## 1. Objective

The objective of this exercise is to understand how HTTP communication works between a client and a web server and how to analyse HTTP access logs using Python.

We use Python to extract information from a server access log and identify:

1. Total number of HTTP requests.
2. Number of requests for each HTTP status code.
3. Success rate of requests.
4. URL path with the highest number of 404 errors.
5. HTTP methods used by clients.

---

## 2. What is HTTP?

HTTP stands for Hypertext Transfer Protocol.

It is a communication protocol used by clients and servers to exchange information over a network.

For example:

- A user opens a website in a browser.
- The browser sends an HTTP request.
- The web server processes the request.
- The server sends an HTTP response.

### Basic HTTP communication

```text
Client / Browser
       |
       | HTTP Request
       | GET /courses
       |
       v
   Web Server
       |
       | HTTP Response
       | 200 OK
       |
       v
Client / Browser
```

### What is a client?

A client is the application or system that sends a request.

Examples:

- Chrome browser
- Firefox browser
- Mobile application
- Postman
- Another application communicating with an API

### What is a server?

A server receives client requests, processes them, and sends responses.

Examples:

- NGINX
- Apache
- Node.js application
- Python application

---

## 3. Understanding HTTP Methods

An HTTP method describes the action the client wants to perform on a resource.

| Method | Purpose |
|---|---|
| GET | Retrieve information |
| POST | Submit information or create a resource |
| PUT | Replace an existing resource |
| PATCH | Update part of a resource |
| DELETE | Delete a resource |

### Examples

GET:

```http
GET /courses HTTP/1.1
```

The client wants to retrieve the courses page or resource.

POST:

```http
POST /courses HTTP/1.1
```

The client is submitting information to the courses endpoint.

PUT:

```http
PUT /courses/101 HTTP/1.1
```

The client wants to replace the resource identified by 101.

PATCH:

```http
PATCH /courses/101 HTTP/1.1
```

The client wants to update part of that resource.

DELETE:

```http
DELETE /courses/101 HTTP/1.1
```

The client wants to delete that resource.

Important: The HTTP method describes the intended operation. The server's implementation determines what actually happens.

---

## 4. Understanding HTTP Status Codes

An HTTP status code is a three-digit number returned by the server to describe the result of a request.

### Status code categories

| Category | Meaning |
|---|---|
| 2xx | Successful response |
| 3xx | Redirection |
| 4xx | Client-side request error |
| 5xx | Server-side error |

### Important status codes

| Code | Meaning | Explanation |
|---|---|---|
| 200 | OK | Request completed successfully |
| 201 | Created | A resource was created successfully |
| 301 | Moved Permanently | Resource has permanently moved |
| 404 | Not Found | Requested resource could not be found |
| 500 | Internal Server Error | Server encountered an unexpected problem |
| 503 | Service Unavailable | Server is temporarily unable to handle the request |

### Difference between 404 and 503

404 Not Found:

The server was reached, but the requested resource could not be found.

Possible investigation:

- Does the URL exist?
- Was the page deleted or renamed?
- Is the application routing configured correctly?
- Is a reverse proxy forwarding the request to the correct path?

503 Service Unavailable:

The server is temporarily unable to handle the request.

Possible investigation:

- Is the application overloaded?
- Are application instances healthy?
- Is a backend dependency unavailable?
- Is maintenance in progress?

A 404 does not automatically mean the server is down. A 503 does not automatically mean the entire infrastructure is down.

---

## 5. What is an HTTP Access Log?

An access log records requests received by a web server or application.

It can contain information such as:

- Client IP address
- HTTP method
- Requested URL path
- HTTP version
- Response status code
- Response size
- Request processing time

Example log entry (illustrative):

```text
192.168.1.10 - - "GET /courses HTTP/1.1" 200 1024 45ms
```

Interpretation:

| Field | Value | Meaning |
|---|---|---|
| Client IP | 192.168.1.10 | Client making the request |
| Method | GET | Requested operation |
| Path | /courses | Requested resource |
| HTTP version | HTTP/1.1 | Protocol version |
| Status | 200 | Successful response |
| Response size | 1024 | Response size in bytes |
| Response time | 45ms | Processing time recorded in the log |

Access logs are useful when investigating application behaviour, request patterns, and errors.

---

## 6. Python Script: http_codes.py

### Complete script

```python
import re
from collections import Counter

pat = re.compile(r'^(\S+) .*"(\w+) (\S+) HTTP/1.1" (\d{3}) \d+ (\d+)ms$')

rows = [
    pat.match(line).groups()
    for line in open("../data/access.log")
    if pat.match(line)
]

codes = Counter(row[3] for row in rows)

print("Requests:", len(rows))

for code in sorted(codes):
    print(f"  {code}: {codes[code]}")

ok = sum(
    count for code, count in codes.items()
    if code.startswith(("2", "3"))
)

print(f"Success rate (2xx + 3xx): {ok / len(rows) * 100:.1f} %")

not_found = Counter(
    row[2] for row in rows if row[3] == "404"
).most_common(1)[0]

print(f"Most 404s: {not_found[0]} ({not_found[1]})")

print("Methods:", dict(Counter(row[1] for row in rows)))
```

---

## 7. Line-by-Line Code Explanation

### Part 1: Import Python modules

```python
import re
from collections import Counter
```

`re`:

- Python's regular expression module.
- Helps search for patterns in text.
- Used here to extract information from access log entries.

`Counter`:

- Available in Python's collections module.
- Counts how many times each value appears.
- Useful for counting status codes, methods, and URL paths.

Example:

```python
from collections import Counter

methods = ["GET", "POST", "GET", "GET", "POST"]

print(Counter(methods))
```

Output:

```text
Counter({'GET': 3, 'POST': 2})
```

Instead of manually counting each method, Python counts them automatically.

### Part 2: Compile the regular expression

```python
pat = re.compile(r'^(\S+) .*"(\w+) (\S+) HTTP/1.1" (\d{3}) \d+ (\d+)ms$')
```

This line defines the expected structure of a log entry.

Understanding the pattern:

| Pattern | Meaning |
|---|---|
| `r` | Raw string; preserves backslashes for regex |
| `^` | Start of the line |
| `(\S+)` | Capture one or more non-whitespace characters |
| `.*` | Match any characters between fields |
| `"` | Match a quotation mark |
| `(\w+)` | Capture the HTTP method |
| `(\S+)` | Capture the request path |
| `HTTP/1.1` | Match the HTTP version |
| `(\d{3})` | Capture a three-digit status code |
| `\d+` | Match one or more digits |
| `(\d+)ms` | Capture response time in milliseconds |
| `$` | End of the line |

The parentheses `()` create capture groups. These are the values we extract using `.groups()`.

### Part 3: Read the access log

```python
rows = [
    pat.match(line).groups()
    for line in open("../data/access.log")
    if pat.match(line)
]
```

Let's understand this in smaller parts.

`open("../data/access.log")`

Opens the access log file.

Why `../data/access.log`?

Our script is inside the `day-03` folder.

The data directory is one level above it.

```text
cbc-internship-cloud/
│
├── data/
│   └── access.log
│
└── day-03/
    └── http_codes.py
```

Therefore, `..` means go one directory level up.

`for line in ...`

Reads each line from the file.

`pat.match(line)`

Checks whether the line matches the regular expression.

`.groups()`

Extracts all captured values from the matching line as a tuple.

`if pat.match(line)`

Includes only lines that match the expected pattern.

The result is stored in `rows`.

Each row contains six extracted values:

```text
row[0] = Client IP
row[1] = HTTP method
row[2] = Request path
row[3] = Status code
row[4] = Response size
row[5] = Response time
```

Python uses zero-based indexing. This means the first element is at index 0, not 1.

### Part 4: Count status codes

```python
codes = Counter(row[3] for row in rows)
```

`row[3]` selects the status code from each extracted log entry.

`Counter()` counts how many times each status code appears.

For example:

```python
codes = Counter(["200", "200", "404", "500", "200"])
```

Output:

```text
Counter({'200': 3, '404': 1, '500': 1})
```

This helps us understand how many requests succeeded or failed.

### Part 5: Count total requests

```python
print("Requests:", len(rows))
```

`len()` returns the number of extracted log entries.

Our actual output:

```text
Requests: 500
```

This means the script successfully processed 500 matching requests.

### Part 6: Print status codes in sorted order

```python
for code in sorted(codes):
    print(f"  {code}: {codes[code]}")
```

`sorted(codes)` sorts the status-code keys.

`for code in ...` loops through each status code.

`codes[code]` retrieves its count.

`f"..."` is an f-string, which allows Python variables to be inserted into text.

Our actual output:

```text
200: 394
201: 24
301: 22
404: 31
500: 15
503: 14
```

### Part 7: Calculate the success rate

```python
ok = sum(
    count for code, count in codes.items()
    if code.startswith(("2", "3"))
)
```

This calculates the number of successful and redirected requests.

`codes.items()` returns the status-code and count pairs.

`code.startswith(("2", "3"))` checks whether the status code begins with 2 or 3.

Therefore, it includes:

- 2xx successful responses.
- 3xx redirection responses.

`sum()` adds the corresponding request counts.

Our calculation:

```text
200 = 394
201 = 24
301 = 22

Total = 440
```

Next:

```python
print(f"Success rate (2xx + 3xx): {ok / len(rows) * 100:.1f} %")
```

Formula:

Success Rate = (2xx + 3xx requests / Total requests) × 100

Using our actual numbers:

```text
(440 / 500) * 100 = 88%
```

Output:

```text
Success rate (2xx + 3xx): 88.0 %
```

The `.1f` formatting displays the percentage with one digit after the decimal point.

### Part 8: Find the URL path with the most 404 errors

```python
not_found = Counter(
    row[2] for row in rows if row[3] == "404"
).most_common(1)[0]
```

This identifies the URL path that returned 404 most frequently.

Breaking it down:

`row[3] == "404"`

Selects only requests with a 404 response.

`row[2]`

Extracts the requested URL path.

`Counter()`

Counts how often each selected path appears.

`.most_common(1)`

Returns the most frequently occurring path and its count.

`[0]`

Selects the first result from the returned list.

Our actual output:

```text
Most 404s: /courses (7)
```

This means `/courses` returned a 404 response seven times.

### Part 9: Count HTTP methods

```python
print("Methods:", dict(Counter(row[1] for row in rows)))
```

`row[1]` extracts the HTTP method.

`Counter()` counts each method.

`dict()` converts the Counter object into a regular Python dictionary for display.

Our actual output:

```text
Methods: {'GET': 362, 'POST': 138}
```

This means:

- GET requests: 362
- POST requests: 138

Total:

```text
362 + 138 = 500
```

---

## 8. Actual Execution Results

Command executed:

```bash
python3 http_codes.py
```

Output:

```text
Requests: 500
  200: 394
  201: 24
  301: 22
  404: 31
  500: 15
  503: 14
Success rate (2xx + 3xx): 88.0 %
Most 404s: /courses (7)
Methods: {'GET': 362, 'POST': 138}
```

### Result analysis

Total requests: 500

Successful and redirected requests:

```text
394 + 24 + 22 = 440
```

4xx client errors:

```text
404 = 31
```

5xx server errors:

```text
500 + 503 = 29
```

Requests outside the 2xx and 3xx categories:

```text
31 + 29 = 60
```

Success rate:

```text
440 / 500 * 100 = 88%
```

![notes-output](notes-output_day3.png)

---

## 9. DevOps Relevance

HTTP log analysis is useful in day-to-day DevOps and production support activities.

Examples:

1. **Application troubleshooting:** Investigate 404 errors and identify missing resources.
2. **Server troubleshooting:** Investigate 500 and 503 errors.
3. **Monitoring:** Track response patterns and error rates.
4. **Automation:** Use Python to analyse large log files instead of manually reading each entry.
5. **Incident investigation:** Identify which endpoints are producing repeated errors.

For example, if a monitoring system reports an increase in 503 responses, a DevOps engineer may investigate application health, resource usage, backend dependencies, and load balancer health checks.

---

## 10. Important Concepts to Remember

| Concept | Meaning |
|---|---|
| HTTP | Communication protocol between clients and servers |
| HTTP method | Describes the requested operation |
| HTTP status code | Describes the result of a request |
| Access log | Records HTTP requests and responses |
| Regular expression | Pattern used to identify and extract text |
| `Counter` | Counts occurrences of values |
| `len()` | Returns the number of elements |
| `sorted()` | Sorts values |
| `sum()` | Adds numeric values |
| `.groups()` | Returns captured regex groups |
| `.most_common(1)` | Returns the most frequent item |

---

## 11. Practice Questions

1. What is HTTP?
2. What happens when a browser sends a GET request?
3. What is the difference between GET and POST?
4. What is the difference between HTTP 404 and HTTP 503?
5. What is the purpose of an access log?
6. Why are we using Python's `re` module?
7. What does `Counter()` do?
8. Why are we using `row[3]` to extract status codes?
9. How did we calculate the 88% success rate?
10. Why is identifying the most frequent 404 path useful for troubleshooting?

---

## Final Learning

Through this exercise, I learned how HTTP requests and response codes are recorded in access logs and how Python can extract and analyse this information.

I also understood how log analysis can help identify request patterns, missing resources, and server-side errors during troubleshooting.
