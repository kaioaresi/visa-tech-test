#!/usr/bin/env sh
set -e

MYSQL_HOST="${MYSQL_HOST:-localhost}"
MYSQL_PORT="${MYSQL_PORT:-3306}"
MYSQL_DATABASE="${MYSQL_DATABASE:-lab1visa}"
MYSQL_USER="${MYSQL_USER:-trino}"
MYSQL_PASSWORD="${MYSQL_PASSWORD:-visa@123}"

echo "Creating MySQL anime and country dimension data..."

attempt=1
until mysql -h "${MYSQL_HOST}" -P "${MYSQL_PORT}" -u "${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" -e "SELECT 1" >/dev/null 2>&1; do
  if [ "${attempt}" -ge 30 ]; then
    echo "Could not connect to MySQL after ${attempt} attempts." >&2
    exit 1
  fi

  attempt=$((attempt + 1))
  sleep 2
done

mysql -h "${MYSQL_HOST}" -P "${MYSQL_PORT}" -u "${MYSQL_USER}" -p"${MYSQL_PASSWORD}" "${MYSQL_DATABASE}" <<'SQL'
DROP TABLE IF EXISTS watch_anime_collections;
DROP TABLE IF EXISTS animes;
DROP TABLE IF EXISTS anime_studios;
DROP TABLE IF EXISTS anime_genres;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS customer_segments;
DROP TABLE IF EXISTS regions;

CREATE TABLE regions (
  region_id INT PRIMARY KEY,
  country VARCHAR(80),
  region_name VARCHAR(80)
);

INSERT INTO regions VALUES
(1, 'Japan', 'Asia'),
(2, 'United States', 'North America'),
(3, 'Switzerland', 'Europe'),
(4, 'Germany', 'Europe');

CREATE TABLE anime_genres (
  genre_id INT PRIMARY KEY,
  genre_name VARCHAR(80) NOT NULL
);

INSERT INTO anime_genres VALUES
(1, 'Shonen'),
(2, 'Seinen'),
(3, 'Mecha'),
(4, 'Adventure'),
(5, 'Psychological');

CREATE TABLE anime_studios (
  studio_id INT PRIMARY KEY,
  studio_name VARCHAR(120) NOT NULL,
  country VARCHAR(80) NOT NULL
);

INSERT INTO anime_studios VALUES
(1, 'Toei Animation', 'Japan'),
(2, 'Pierrot', 'Japan'),
(3, 'Madhouse', 'Japan'),
(4, 'Bones', 'Japan'),
(5, 'MAPPA', 'Japan'),
(6, 'Sunrise', 'Japan'),
(7, 'Gainax', 'Japan');

CREATE TABLE animes (
  anime_id INT PRIMARY KEY,
  anime_name VARCHAR(160) NOT NULL,
  studio_id INT NOT NULL,
  genre_id INT NOT NULL,
  release_year INT NOT NULL,
  popularity_score DECIMAL(4, 2) NOT NULL,
  age_rating VARCHAR(20) NOT NULL
);

INSERT INTO animes VALUES
(1, 'Dragon Ball Z', 1, 1, 1989, 9.40, 'PG-13'),
(2, 'Naruto', 2, 1, 2002, 9.10, 'PG-13'),
(3, 'Death Note', 3, 5, 2006, 9.30, 'R'),
(4, 'Fullmetal Alchemist Brotherhood', 4, 1, 2009, 9.50, 'PG-13'),
(5, 'Attack on Titan', 5, 2, 2013, 9.60, 'R'),
(6, 'One Piece', 1, 4, 1999, 9.70, 'PG-13'),
(7, 'Cowboy Bebop', 6, 2, 1998, 9.20, 'R'),
(8, 'Neon Genesis Evangelion', 7, 3, 1995, 9.00, 'R'),
(9, 'Jujutsu Kaisen', 5, 1, 2020, 9.00, 'R'),
(10, 'Demon Slayer', 1, 1, 2019, 9.20, 'R');

CREATE TABLE watch_anime_collections (
  collection_id INT PRIMARY KEY,
  watch_id INT NOT NULL,
  anime_id INT NOT NULL,
  collection_name VARCHAR(160) NOT NULL
);

INSERT INTO watch_anime_collections VALUES
(1, 1, 1, 'Capsule Digital Classic'),
(2, 3, 2, 'Hidden Leaf Sports Edition'),
(3, 7, 3, 'Kira Investigation Dress Watch'),
(4, 9, 4, 'Alchemist Moonphase Collection'),
(5, 13, 5, 'Survey Corps Chronograph'),
(6, 14, 6, 'Grand Line Diver'),
(7, 15, 7, 'Bebop Snowflake Edition'),
(8, 16, 8, 'Eva Reverso Tribute'),
(9, 18, 9, 'Cursed Energy Royal Oak'),
(10, 19, 10, 'Hashira Overseas Edition');

SELECT * FROM regions;
SELECT * FROM animes;
SELECT * FROM watch_anime_collections;
SQL

echo "MySQL initialized successfully."
