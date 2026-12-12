package main

import (
	"encoding/json"
	"log"
	"net/http"
	"os"
	"time"
)

type Incident struct {
	ID       string `json:"id"`
	Location string `json:"location"`
	Device   string `json:"device"`
	Issue    string `json:"issue"`
	Status   string `json:"status"`
}

var incidents = []Incident{
	{"INC-001", "Gedung A Lantai 2", "Access Point AP-A2", "Wi-Fi putus-putus", "OPEN"},
	{"INC-002", "Laboratorium Jaringan", "Switch SW-LAB1", "Port 12 tidak aktif", "IN_PROGRESS"},
	{"INC-003", "Perpustakaan", "Router RT-LIB", "Latensi tinggi", "RESOLVED"},
}

func writeJSON(w http.ResponseWriter, v any) {
	w.Header().Set("Content-Type", "application/json")
	json.NewEncoder(w).Encode(v)
}

func main() {
	student := os.Getenv("STUDENT_ID")
	if student == "" {
		student = "unknown"
	}
	http.HandleFunc("/healthz", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, map[string]any{"status": "healthy", "service": "campus-helpdesk-api", "student": student, "time": time.Now().UTC().Format(time.RFC3339)})
	})
	http.HandleFunc("/api/incidents", func(w http.ResponseWriter, r *http.Request) {
		writeJSON(w, map[string]any{"student": student, "total": len(incidents), "incidents": incidents})
	})
	log.Println("campus-helpdesk-api listening on :8080")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
