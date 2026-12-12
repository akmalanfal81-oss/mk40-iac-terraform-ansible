FROM golang:1.22-alpine AS build
WORKDIR /src
COPY go.mod main.go ./
RUN CGO_ENABLED=0 go build -o /helpdesk main.go

FROM alpine:3.20
RUN adduser -D app
COPY --from=build /helpdesk /helpdesk
USER app
EXPOSE 8080
ENTRYPOINT ["/helpdesk"]
