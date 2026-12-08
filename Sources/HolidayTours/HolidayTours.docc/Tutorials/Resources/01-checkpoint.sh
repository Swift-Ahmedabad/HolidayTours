# With the server still running in another terminal, verify the checkpoint:

# 1. The route answers with 200 OK and the expected body.
curl -i http://127.0.0.1:8080/hello
# HTTP/1.1 200 OK
# content-type: text/plain; charset=utf-8
#
# Hello, world!

# 2. The package builds without errors.
swift build

# 3. Stop the server with Ctrl+C, then start it again:
swift run HolidayTours serve
