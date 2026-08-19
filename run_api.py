import multiprocessing
import os

import uvicorn
from dotenv import load_dotenv

from main import app
from paths import get_base_dir

if __name__ == "__main__":
    multiprocessing.freeze_support()
    load_dotenv(get_base_dir() / ".env")
    host = os.environ.get("HOST", "0.0.0.0")
    port = int(os.environ.get("PORT", "3003"))
    uvicorn.run(app, host=host, port=port, reload=False, workers=1)
