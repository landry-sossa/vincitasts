import os


class Config:
    APP_VERSION = os.environ.get("APP_VERSION", "dev")
    SECRET_KEY = os.environ.get("SECRET_KEY", "")
    STORAGE_ACCESS_KEY_ID = os.environ.get("STORAGE_ACCESS_KEY_ID", "")
    STORAGE_SECRET_ACCESS_KEY = os.environ.get("STORAGE_SECRET_ACCESS_KEY", "")
    DB_PATH = os.environ.get("VINCITASKS_DB", "vincitasks.db")
    DATABASE = DB_PATH
