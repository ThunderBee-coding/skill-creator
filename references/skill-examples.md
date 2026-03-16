# Skill Examples

Real-world examples of well-structured skills for reference.

## Example 1: Simple API Wrapper (bash)

```
weather-check/
├── _meta.json
├── SKILL.md
└── scripts/
    └── weather.sh
```

**SKILL.md frontmatter:**
```yaml
---
name: weather-check
description: Get current weather and forecasts. Use when user asks about weather, temperature, rain, forecast, or climate conditions for any location.
---
```

**weather.sh pattern:**
```bash
#!/usr/bin/env bash
set -e
: "${OPENWEATHER_API_KEY:?Error: OPENWEATHER_API_KEY not set}"

case "$1" in
  current) curl -s "https://api.openweathermap.org/data/2.5/weather?q=${2}&appid=${OPENWEATHER_API_KEY}" | python3 -m json.tool ;;
  forecast) curl -s "https://api.openweathermap.org/data/2.5/forecast?q=${2}&appid=${OPENWEATHER_API_KEY}" | python3 -m json.tool ;;
  *) echo "Usage: weather.sh current CITY | forecast CITY" >&2; exit 1 ;;
esac
```

---

## Example 2: Data Processing (Python)

```
csv-analyzer/
├── _meta.json
├── SKILL.md
├── scripts/
│   └── analyze.py
└── references/
    └── examples.md
```

**SKILL.md excerpt:**
```markdown
## Commands

### Analyze a CSV file
```bash
python3 {baseDir}/scripts/analyze.py --file /path/to/data.csv --summary
```

### Generate chart data
```bash
python3 {baseDir}/scripts/analyze.py --file /path/to/data.csv --chart bar --column revenue
```
```

**analyze.py pattern:**
```python
#!/usr/bin/env python3
import argparse, json, sys
import pandas as pd

def main():
    p = argparse.ArgumentParser()
    p.add_argument("--file", required=True)
    p.add_argument("--summary", action="store_true")
    p.add_argument("--chart", choices=["bar", "line", "scatter"])
    p.add_argument("--column")
    args = p.parse_args()

    df = pd.read_csv(args.file)

    if args.summary:
        print(json.dumps(df.describe().to_dict(), indent=2))
    elif args.chart:
        if not args.column:
            print("Error: --column required for --chart", file=sys.stderr)
            sys.exit(1)
        # ... chart logic

if __name__ == "__main__":
    main()
```

---

## Example 3: Node.js API Client

**scripts/search.js pattern:**
```javascript
#!/usr/bin/env node
const https = require('https');

const API_KEY = process.env.SERVICE_API_KEY;
if (!API_KEY) {
  console.error('Error: SERVICE_API_KEY not set');
  process.exit(1);
}

async function fetchData(query, options = {}) {
  return new Promise((resolve, reject) => {
    const params = new URLSearchParams({ q: query, apiKey: API_KEY, ...options });
    https.get(`https://api.example.com/v1/search?${params}`, (res) => {
      let data = '';
      res.on('data', chunk => data += chunk);
      res.on('end', () => resolve(JSON.parse(data)));
    }).on('error', reject);
  });
}

// Parse CLI args
const [,, query, ...rest] = process.argv;
if (!query) { console.log('Usage: search.js QUERY [--limit N]'); process.exit(0); }

fetchData(query).then(result => console.log(JSON.stringify(result, null, 2)));
```

---

## Trigger Phrase Examples (description frontmatter)

Good trigger descriptions match user intent:

| Use Case | Good Description |
|----------|-----------------|
| Calendar | "Manage calendar events. Use when user asks to schedule, reschedule, cancel, or list appointments, meetings, or reminders." |
| File search | "Search files on the server. Use when user wants to find files by name, content, size, or date." |
| Database | "Query the production database. Use when user asks about data, records, statistics, or wants to run database queries." |
| Monitoring | "Check system health. Use when user asks about server status, CPU/RAM usage, uptime, or service availability." |
