package main

import (
	"bytes"
	"crypto/tls"
	"encoding/json"
	"flag"
	"fmt"
	"log"
	"math/rand"
	"net/http"
	"strconv"
	"time"
)

var SPLUNK_HEC_URL string
var HEC_TOKEN = "68341452-44ba-4928-bb3f-c9faa672e64d" // this a throwaway key on my localhost instance of splunk, fight me
var INDEX_NAME string
var SOURCE_TYPE string
var ACTIONS = []string{"login", "logout"}
var BATCH_SIZE int

type Event struct {
	Host       string    `json:"host"`
	Sourcetype string    `json:"sourcetype"`
	Source     string    `json:"source"`
	Index      string    `json:"index"`
	Time       string    `json:"time"`
	Event      EventBody `json:"event"`
}

type EventBody struct {
	Action   string `json:"action"`
	User     string `json:"user"`
	Result   string `json:"result"`
	Severity string `json:"severity"`
}

func generateEvent() []byte {

	event := Event{
		Host:       fmt.Sprintf("192.168.1.%d", rand.Intn(255)),
		Sourcetype: SOURCE_TYPE,
		Source:     "hec_spammer",
		Index:      INDEX_NAME,
		Time:       strconv.FormatInt(time.Now().Unix(), 10),
		Event: EventBody{
			Action:   ACTIONS[rand.Intn(len(ACTIONS))],
			User:     fmt.Sprintf("user_%d", rand.Intn(1024)),
			Result:   "success",
			Severity: "info",
		},
	}
	jsonData, err := json.Marshal(event)
	if err != nil {
		log.Fatalf("Error marshaling JSON: %v", err)
	}
	return jsonData
}

func generatePayload() *[]byte {
	var payload []byte
	for range BATCH_SIZE {
		payload = append(payload, generateEvent()...)
	}
	return &payload
}

func main() {

	flag.StringVar(&SPLUNK_HEC_URL, "target", "https://localhost:8088/services/collector", "the URL to send events to")
	flag.StringVar(&INDEX_NAME, "index", "main", "the index to use for the events")
	flag.StringVar(&SOURCE_TYPE, "sourcetype", "authlogs", "the sourcetype to use for the events")
	flag.IntVar(&BATCH_SIZE, "batchsize", 1000, "number of events to send per batch")
	flag.Parse()

	start := time.Now().Unix()
	for {
		if time.Now().Unix()-start > 600 {
			break
		}
		payload := generatePayload()

		req, err := http.NewRequest("POST", SPLUNK_HEC_URL, bytes.NewReader(*payload))
		if err != nil {
			log.Fatalf("Error creating request: %v", err)
		}

		req.Header.Set("Content-Type", "application/json")
		req.Header.Set("Authorization", fmt.Sprint("Splunk ", HEC_TOKEN))

		tr := &http.Transport{
			TLSClientConfig: &tls.Config{InsecureSkipVerify: true},
		}
		client := &http.Client{Transport: tr}

		resp, err := client.Do(req)
		if err != nil {
			log.Printf("Error sending request: %v", err)
			time.Sleep(2 * time.Second)
			continue
		}
		log.Printf("Sending %d logs of index=%s sourcetype=%s => %s\n", BATCH_SIZE, INDEX_NAME, SOURCE_TYPE, resp.Status)
		resp.Body.Close()
	}
}
