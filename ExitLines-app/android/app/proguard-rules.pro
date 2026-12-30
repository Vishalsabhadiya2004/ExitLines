# Room creates its database classes by reflection (WorkManager, used by the ads SDK).
# Without this, release builds crash on start: "Failed to create an instance of WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
