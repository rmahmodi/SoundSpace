create table countries (

country_id INTEGER GENERATED always as identity primary key,
country_name VARCHAR(100) not null unique ,
country_code char(2) unique 

)

create table users (

user_id integer generated always as identity primary key,
country_id integer,
username varchar(50) not null unique,
email VARCHAR(255) NOT NULL unique,
constraint chk_users_email_format check (email ~* '^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$'),
gender varchar(20) not null,
constraint chk_user_gender check(gender in ('Male', 'Female', 'Non-binary', 'Prefer not to say')),
birth_date date not null,
join_date date not null default CURRENT_DATE,
CONSTRAINT FK_users_country 
   FOREIGN KEY (country_id)
   REFERENCES countries (country_id)
   ON DELETE SET NULL
 
);

CREATE TABLE plans (
    plan_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    plan_name VARCHAR(50) NOT NULL,
    duration_months INTEGER, 
    price NUMERIC(10, 2) NOT NULL, 
    
    CONSTRAINT chk_plans_price_positive CHECK (price >= 0)
);


CREATE TABLE subscriptions (
    subscription_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    plan_id INTEGER NOT NULL,
    start_date DATE NOT NULL DEFAULT CURRENT_DATE,
    end_date DATE, 
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    
    CONSTRAINT fk_subscriptions_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_subscriptions_plan 
        FOREIGN KEY (plan_id) 
        REFERENCES plans(plan_id)
        ON DELETE RESTRICT 
);


CREATE TABLE genres (

    genre_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    genre_name VARCHAR(100) NOT NULL UNIQUE
);


CREATE TABLE artists (

    artist_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_id INTEGER,
    artist_name VARCHAR(200) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    birth_date DATE,
    website_url VARCHAR(500),
    artist_type VARCHAR(20),
    musicbrainz_id UUID UNIQUE,
    itunes_artist_id BIGINT UNIQUE,
    begin_year SMALLINT,
    end_year SMALLINT,
    
  
    CONSTRAINT chk_artists_type CHECK (
        artist_type IN ('Person', 'Group', 'Unknown')
    ),
    
   
    CONSTRAINT chk_artists_begin_year CHECK (
        begin_year IS NULL OR (begin_year >= 1900 AND begin_year <= 2100)
    ),
    CONSTRAINT chk_artists_end_year CHECK (
        end_year IS NULL OR (end_year >= 1900 AND end_year <= 2100)
    ),
    
  
    CONSTRAINT fk_artists_country 
        FOREIGN KEY (country_id) 
        REFERENCES countries(country_id)
        ON DELETE SET NULL
);


CREATE TABLE albums (
    album_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    artist_id INTEGER NOT NULL,
    genre_id INTEGER NOT NULL,
    album_title VARCHAR(255) NOT NULL,
    release_date DATE,
    itunes_collection_id BIGINT UNIQUE,
    
    CONSTRAINT fk_albums_artist 
        FOREIGN KEY (artist_id) 
        REFERENCES artists(artist_id)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_albums_genre 
        FOREIGN KEY (genre_id) 
        REFERENCES genres(genre_id)
        ON DELETE RESTRICT
);


CREATE TABLE tracks (

    track_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    album_id INTEGER,
    genre_id INTEGER NOT NULL,
    track_title VARCHAR(255) NOT NULL,
    release_date DATE,
    duration INTEGER NOT NULL,
    itunes_track_id BIGINT UNIQUE,
    

    CONSTRAINT chk_tracks_duration CHECK (duration > 0),
    

    CONSTRAINT fk_tracks_album 
        FOREIGN KEY (album_id) 
        REFERENCES albums(album_id)
        ON DELETE SET NULL,
        
    CONSTRAINT fk_tracks_genre 
        FOREIGN KEY (genre_id) 
        REFERENCES genres(genre_id)
        ON DELETE RESTRICT
);


CREATE TABLE payments (
    payment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    subscription_id INTEGER NOT NULL,
    payment_date TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount NUMERIC(10, 2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    
    CONSTRAINT chk_payments_amount CHECK (amount >= 0),
    CONSTRAINT chk_payments_status CHECK (payment_status IN ('Success', 'Failed', 'Pending', 'Refunded')),
    
    CONSTRAINT fk_payments_subscription 
        FOREIGN KEY (subscription_id) 
        REFERENCES subscriptions(subscription_id)
        ON DELETE CASCADE
);


CREATE TABLE track_artists (
    track_id INTEGER NOT NULL,
    artist_id INTEGER NOT NULL,
    
    PRIMARY KEY (track_id, artist_id),
    
    CONSTRAINT fk_ta_track 
        FOREIGN KEY (track_id) 
        REFERENCES tracks(track_id)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_ta_artist 
        FOREIGN KEY (artist_id) 
        REFERENCES artists(artist_id)
        ON DELETE CASCADE
);


CREATE TABLE playlists (
    playlist_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    playlist_name VARCHAR(150) NOT NULL,
    is_public BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    
    CONSTRAINT fk_playlists_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id)
        ON DELETE CASCADE
);


CREATE TABLE playlist_tracks (
    playlist_id INTEGER NOT NULL,
    track_id INTEGER NOT NULL,
    position INTEGER NOT NULL,
    
    PRIMARY KEY (playlist_id, track_id),
    
    CONSTRAINT uq_playlist_position UNIQUE (playlist_id, position),
    
    CONSTRAINT fk_pt_playlist 
        FOREIGN KEY (playlist_id) 
        REFERENCES playlists(playlist_id)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_pt_track 
        FOREIGN KEY (track_id) 
        REFERENCES tracks(track_id)
        ON DELETE CASCADE
);


CREATE TABLE artist_follows (
    user_id INTEGER NOT NULL,
    artist_id INTEGER NOT NULL,
    
    PRIMARY KEY (user_id, artist_id),
    
    CONSTRAINT fk_af_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_af_artist 
        FOREIGN KEY (artist_id) 
        REFERENCES artists(artist_id)
        ON DELETE CASCADE
);


CREATE TABLE listening_history (
   
    listening_history_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER NOT NULL,
    track_id INTEGER NOT NULL,
    played_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    duration_listened INTEGER NOT NULL, -- seconds
    
    CONSTRAINT chk_history_duration CHECK (duration_listened >= 0),
    
    CONSTRAINT fk_lh_user 
        FOREIGN KEY (user_id) 
        REFERENCES users(user_id)
        ON DELETE CASCADE,
        
    CONSTRAINT fk_lh_track 
        FOREIGN KEY (track_id) 
        REFERENCES tracks(track_id)
        ON DELETE CASCADE
);

CREATE INDEX idx_lh_user_id ON listening_history(user_id);
CREATE INDEX idx_lh_track_id ON listening_history(track_id);
   


ALTER TABLE subscriptions
ADD CONSTRAINT chk_subscriptions_status
CHECK (
    status IN ('Active', 'Expired', 'Cancelled', 'Pending')
);

CREATE UNIQUE INDEX uq_subscriptions_one_active_per_user
ON subscriptions(user_id)
WHERE status = 'Active';

ALTER TABLE playlist_tracks
ADD CONSTRAINT chk_playlist_tracks_position
CHECK (position > 0);

ALTER TABLE tracks
RENAME COLUMN duration TO duration_ms