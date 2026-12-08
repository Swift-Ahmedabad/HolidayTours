swift run HolidayTours serve --hostname 127.0.0.1 --port 8080
# Server started on http://127.0.0.1:8080

# In another terminal:
curl -i http://127.0.0.1:8080/hello
# HTTP/1.1 200 OK
# content-type: text/plain; charset=utf-8
#
# Hello, world!
