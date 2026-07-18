# Trip.com SOA2 API - Unauthenticated Access

## Vulnerability Analysis

### Endpoint
```
GET https://www.trip.com/restapi/soa2/37106/userRecognize
```

### Authentication Required
**NONE** - The endpoint is publicly accessible without:
- Session cookies
- API keys / tokens
- Authorization headers
- IP restrictions

### Response
```json
{
  "ResponseStatus": {
    "Ack": "Success",
    "Extension": [
      {"Id": "CLOGGING_TRACE_ID", "Value": "..."},
      {"Id": "RootMessageId", "Value": "..."}
    ]
  },
  "userTypes": ["NON_EU"]
}
```

### Impact
1. Unauthenticated access to internal SOA2 API
2. User classification data exposed (EU vs NON-EU)
3. Internal tracing system revealed (CLOGGING)
4. Potential for other unauthenticated methods on same service

### Infrastructure
- Framework: Java SOA2
- API Pattern: /restapi/soa2/{serviceId}/{method}
- Service ID: 37106 (User Recognition)
- Host: www.trip.com (High Priority Asset)
- CDN: Akamai
- Server Timezone: UTC+8 (China)
- Reward: 2x Critical Campaign → up to $11,000
