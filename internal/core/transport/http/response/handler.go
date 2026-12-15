package core_http_response

import (
	"encoding/json"
	"fmt"
	core_logger "go_todo_app/internal/core/logger"
	"net/http"

	"go.uber.org/zap"
)

type HTTPResponseHandler struct {
	log *core_logger.Logger
	rw  http.ResponseWriter
}

func NewHTTPResponseHandler(log *core_logger.Logger, rw http.ResponseWriter) *HTTPResponseHandler {
	return &HTTPResponseHandler{log: log, rw: rw}
}

func (h *HTTPResponseHandler) PanicResponse(p any, message string) {
	statusCode := http.StatusInternalServerError
	err := fmt.Errorf("unexpented panic %v", p)

	h.log.Error(message, zap.Error(err))
	h.rw.WriteHeader(statusCode)

	response := map[string]string{
		"message": message,
		"err":     err.Error(),
	}

	if err := json.NewEncoder(h.rw).Encode(response); err != nil {
		h.log.Error("write http response", zap.Error(err))
	}
}
