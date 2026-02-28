import functions_framework
import json
import os
import requests
import base64
import re
from google.cloud import storage
from google import genai
from google.genai import types
import firebase_admin
from firebase_admin import credentials

# ------------------------------------------------------------
# 1. Initialize Firebase Admin SDK (if not already)
# ------------------------------------------------------------
if not firebase_admin._apps:
    firebase_admin.initialize_app()

# ------------------------------------------------------------
# 2. Gemini client setup
# ------------------------------------------------------------
GEMINI_API_KEY = os.environ.get('GEMINI_API_KEY')
if not GEMINI_API_KEY:
    raise ValueError("GEMINI_API_KEY environment variable not set.")
client = genai.Client(api_key=GEMINI_API_KEY)

# ------------------------------------------------------------
# 3. Helper: Parse gs:// URI
# ------------------------------------------------------------
def parse_gs_uri(gs_uri: str):
    """
    Parses a gs://bucket/path string into (bucket_name, object_name).
    """
    if not gs_uri.startswith('gs://'):
        raise ValueError('Invalid gs:// URI')
    path = gs_uri[5:]  # remove 'gs://'
    bucket_name, object_name = path.split('/', 1)
    return bucket_name, object_name

# ------------------------------------------------------------
# 4. Fetch image bytes from Google Cloud Storage using gs:// URI
# ------------------------------------------------------------
def fetch_image_bytes_from_gs(gs_uri: str) -> bytes:
    """
    Downloads an image from a gs:// URI and returns its raw bytes.
    """
    bucket_name, object_name = parse_gs_uri(gs_uri)
    storage_client = storage.Client()
    bucket = storage_client.bucket(bucket_name)
    blob = bucket.blob(object_name)
    return blob.download_as_bytes()

# ------------------------------------------------------------
# 5. The core AI analysis function
# ------------------------------------------------------------
def analyze_with_gemini(image_bytes: bytes, latitude=None, longitude=None) -> dict:
    """
    Sends the image to Gemini with the strict prompt and returns parsed JSON.
    """
    # Strict prompt as provided
    prompt = """
You are an AI classification engine for a Malaysian Smart City complaint system aligned with SDG 11.

Your task:
Analyze the photo and classify it STRICTLY using the predefined allowed categories.

Allowed categoryMain values:
Road, Drainage, Streetlight, Garbage, Infrastructure, Overgrown Grass

Allowed subCategories:
Road → Pothole, Crack, Signage Damaged
Drainage → Blocked Drain, Flooding
Streetlight → Not Working, Flickering
Garbage → Illegal Dumping, Uncollected Waste
Infrastructure → Broken Sidewalk, Guardrail Damaged
Overgrown Grass → Vacant Lot, Encroaching Walkway, Blocking Sightline

Allowed priority values:
Urgent → Immediate danger to public safety
High → Significant issue requiring fast attention
Medium → Moderate issue
Low → Minor inconvenience

Return STRICT JSON ONLY.
No markdown.
No explanation outside JSON.
Do not invent new labels.

Format:
{
  "categoryMain": "exact allowed value",
  "categorySub": "exact allowed value",
  "priority": "Urgent | High | Medium | Low",
  "aiAnalysis": "short technical assessment of the issue",
  "aiPriorityReason": "why this priority level was assigned",
  "confidence": 0.0-1.0
}
"""
    # Append location context if provided
    if latitude is not None and longitude is not None:
        prompt += f"\nLocation context: Latitude {latitude}, Longitude {longitude}. Consider proximity to sensitive areas (schools, hospitals) when assigning priority."

    try:
        response = client.models.generate_content(
    	model="gemini-2.5-flash",
    	contents=[
    	    types.Part.from_bytes(data=image_bytes, mime_type="image/jpeg"),
    	    prompt
    	],
    	config=types.GenerateContentConfig(
    	    temperature=0.2,
    	    max_output_tokens=1024
    	)
    )
    except Exception as e:
        return {
            "error": f"Gemini API error: {str(e)}"
        }

    # Extract JSON from response
    return extract_json_from_response(response)

# ------------------------------------------------------------
# 6. Extract JSON from Gemini response
# ------------------------------------------------------------
def extract_json_from_response(response) -> dict:
    try:
        text = response.text
        return json.loads(text)
    except:
        pass

    # fallback
    return {
        "categoryMain": "Road",
        "categorySub": "Unknown",
        "priority": "Medium",
        "aiAnalysis": "Unable to parse AI response",
        "aiPriorityReason": "Parsing failed",
        "confidence": 0.5
    }

# ------------------------------------------------------------
# 7. Cloud Function entry point
# ------------------------------------------------------------
@functions_framework.http
def analyze_road(request):
    """
    HTTP Cloud Function that accepts:
    - JSON with "storage_uri": "gs://..."
    - JSON with "image_url": "https://..."
    - JSON with "image_base64": "..."
    - Optionally "lat" and "long" as JSON fields or query parameters.
    """
    # CORS preflight
    if request.method == 'OPTIONS':
        headers = {
            'Access-Control-Allow-Origin': '*',
            'Access-Control-Allow-Methods': 'POST',
            'Access-Control-Allow-Headers': 'Content-Type',
            'Access-Control-Max-Age': '3600'
        }
        return ('', 204, headers)

    headers = {'Access-Control-Allow-Origin': '*'}

    try:
        request_json = request.get_json(silent=True)
        if not request_json:
            return (json.dumps({"error": "Request must be JSON"}), 400, headers)

        image_bytes = None

        # Case 1: Firebase Storage URI (gs://)
        if 'storage_uri' in request_json:
            gs_uri = request_json['storage_uri']
            try:
                image_bytes = fetch_image_bytes_from_gs(gs_uri)
            except Exception as e:
                return (json.dumps({"error": f"Failed to fetch from GCS: {str(e)}"}), 400, headers)

        # Case 2: Public HTTP URL
        elif 'image_url' in request_json:
            url = request_json['image_url']
            try:
                resp = requests.get(url, timeout=30)
                if resp.status_code != 200:
                    return (json.dumps({"error": f"HTTP {resp.status_code} fetching URL"}), 400, headers)
                image_bytes = resp.content
            except Exception as e:
                return (json.dumps({"error": f"Failed to fetch URL: {str(e)}"}), 400, headers)

        # Case 3: Base64 encoded image
        elif 'image_base64' in request_json:
            try:
                image_bytes = base64.b64decode(request_json['image_base64'])
            except Exception as e:
                return (json.dumps({"error": f"Invalid base64: {str(e)}"}), 400, headers)

        else:
            return (json.dumps({"error": "Must provide one of: storage_uri, image_url, image_base64"}), 400, headers)

        # Optional location parameters
        latitude = request_json.get('lat') or request.args.get('lat')
        longitude = request_json.get('long') or request.args.get('long')

        # Run analysis
        result = analyze_with_gemini(image_bytes, latitude, longitude)

        return (json.dumps(result), 200, headers)

    except Exception as e:
        # Catch-all to prevent unhandled exceptions
        return (json.dumps({"error": f"Internal server error: {str(e)}"}), 500, headers)