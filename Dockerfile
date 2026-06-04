FROM golang:1.25-alpine AS builder

WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /jellyfin-mcp .

FROM alpine:3.21

RUN apk add --no-cache ca-certificates tzdata
COPY --from=builder /jellyfin-mcp /usr/local/bin/jellyfin-mcp

EXPOSE 8080

ENTRYPOINT ["jellyfin-mcp"]
CMD ["--http", "--addr", "0.0.0.0:8080"]
