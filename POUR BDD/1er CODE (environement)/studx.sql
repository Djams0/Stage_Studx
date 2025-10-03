

DROP TABLE IF EXISTS `admin`;
CREATE TABLE IF NOT EXISTS `admin` (
  `id` int NOT NULL AUTO_INCREMENT,
  `statut` enum('admin','employe') NOT NULL DEFAULT 'employe',
  `nom` varchar(100) NOT NULL,
  `prenom` varchar(100) NOT NULL,
  `email` varchar(200) NOT NULL,
  `mdp` varchar(252) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=MyISAM AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `admin`
--

INSERT INTO `admin` (`id`, `statut`, `nom`, `prenom`, `email`, `mdp`, `created_at`, `updated_at`) VALUES
(2, 'admin', 'Ndiaye', 'Mansour Djamil', 'mansourdjamil14@gmail.com', '$2y$10$vOKBfwBQlbs/IgGFG1clXOpNVcnRebwwuG.nEbsEApPSO7mrH8dbi', '2025-02-15 22:19:26', '2025-02-15 22:19:26');

-- --------------------------------------------------------

--
-- Structure de la table `comments`
--

DROP TABLE IF EXISTS `comments`;
CREATE TABLE IF NOT EXISTS `comments` (
  `comment_id` int NOT NULL AUTO_INCREMENT,
  `media_id` int NOT NULL,
  `user_id` int NOT NULL,
  `comment_text` text NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`comment_id`),
  KEY `media_id` (`media_id`),
  KEY `user_id` (`user_id`)
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `episodes`
--

DROP TABLE IF EXISTS `episodes`;
CREATE TABLE IF NOT EXISTS `episodes` (
  `episode_id` int NOT NULL AUTO_INCREMENT,
  `season_id` int NOT NULL,
  `episode_number` int NOT NULL,
  `title` varchar(255) NOT NULL,
  `description` text,
  `duration` time NOT NULL,
  `release_date` date DEFAULT NULL,
  `video_url` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`episode_id`),
  KEY `season_id` (`season_id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `episodes`
--

INSERT INTO `episodes` (`episode_id`, `season_id`, `episode_number`, `title`, `description`, `duration`, `release_date`, `video_url`) VALUES
(1, 1, 1, 'The test', 'uuuuuuuuu', '00:50:00', '2016-11-04', 'https://studx.fr/wp-content/uploads/2025/01/video-output-68B5D8C0-991E-41BA-B0D1-B1A6EAF29DC4.mp4'),
(2, 1, 2, 'The Coronation', 'The pressure of becoming Queen on Elizabeth and her new responsibilities.', '00:50:00', '2016-11-11', 'https://studx.fr/wp-content/uploads/2025/01/video-output-68B5D8C0-991E-41BA-B0D1-B1A6EAF29DC4.mp4'),
(3, 1, 3, 'The First Years', 'Elizabeth struggles with the growing pains of monarchy.', '00:50:00', '2016-11-18', 'https://studx.fr/wp-content/uploads/2025/01/video-output-68B5D8C0-991E-41BA-B0D1-B1A6EAF29DC4.mp4'),
(4, 1, 4, 'Crisis Point', 'The Queen must make hard decisions when the monarchy is questioned.', '00:50:00', '2016-11-25', 'https://studx.fr/wp-content/uploads/2025/01/video-output-22452024-CBC7-4370-BDC7-884274629358.mp4'),
(5, 1, 5, 'The Political Divide', 'Elizabeth deals with political crises threatening her reign.', '00:50:00', '2016-12-02', 'https://studx.fr/wp-content/uploads/2025/01/video-output-22452024-CBC7-4370-BDC7-884274629358.mp4'),
(6, 2, 1, 'New Challenges', 'Elizabeth faces new political challenges.', '00:50:00', '2017-12-08', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(7, 2, 2, 'Family Tensions', 'Internal family tensions affect the monarchy.', '00:50:00', '2017-12-15', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4');

-- --------------------------------------------------------

--
-- Structure de la table `favorites`
--

DROP TABLE IF EXISTS `favorites`;
CREATE TABLE IF NOT EXISTS `favorites` (
  `favorite_id` int NOT NULL AUTO_INCREMENT,
  `profile_id` int NOT NULL,
  `media_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`favorite_id`),
  KEY `profile_id` (`profile_id`),
  KEY `media_id` (`media_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `favorites`
--

INSERT INTO `favorites` (`favorite_id`, `profile_id`, `media_id`, `created_at`) VALUES
(1, 6, 14, '2025-02-01 16:24:51'),
(2, 6, 14, '2025-02-01 16:24:52'),
(3, 6, 4, '2025-02-01 16:55:19');

-- --------------------------------------------------------

--
-- Structure de la table `genres`
--

DROP TABLE IF EXISTS `genres`;
CREATE TABLE IF NOT EXISTS `genres` (
  `genre_id` int NOT NULL AUTO_INCREMENT,
  `genre_name` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`genre_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `genres`
--

INSERT INTO `genres` (`genre_id`, `genre_name`, `created_at`) VALUES
(1, 'Action', '2024-12-30 10:11:51'),
(2, 'Drama', '2024-12-30 10:11:51'),
(3, 'Comedy', '2024-12-30 10:11:51'),
(4, 'Education', '2024-12-30 10:11:51'),
(5, 'Religious', '2024-12-30 10:11:51'),
(6, 'Horror', '2024-12-30 10:11:51'),
(7, 'Science Fiction', '2024-12-30 10:11:51'),
(8, 'Fantasy', '2024-12-30 10:11:51'),
(9, 'Documentary', '2024-12-30 10:11:51'),
(10, 'Anime', '2025-02-15 19:55:12');

-- --------------------------------------------------------

--
-- Structure de la table `likes`
--

DROP TABLE IF EXISTS `likes`;
CREATE TABLE IF NOT EXISTS `likes` (
  `like_id` int NOT NULL AUTO_INCREMENT,
  `profile_id` int NOT NULL,
  `media_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`like_id`),
  KEY `profile_id` (`profile_id`),
  KEY `media_id` (`media_id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `likes`
--

INSERT INTO `likes` (`like_id`, `profile_id`, `media_id`, `created_at`) VALUES
(2, 6, 7, '2025-02-01 16:41:28'),
(3, 6, 4, '2025-02-01 16:55:15'),
(4, 6, 14, '2025-02-01 17:00:11');

-- --------------------------------------------------------

--
-- Structure de la table `media`
--

DROP TABLE IF EXISTS `media`;
CREATE TABLE IF NOT EXISTS `media` (
  `media_id` int NOT NULL AUTO_INCREMENT,
  `title` varchar(255) NOT NULL,
  `description` text NOT NULL,
  `subtitle` varchar(255) DEFAULT NULL,
  `production` varchar(255) NOT NULL,
  `director` varchar(255) NOT NULL,
  `release_date` date DEFAULT NULL,
  `visible` tinyint(1) DEFAULT '1',
  `age_limit` int DEFAULT NULL,
  `num_views` int DEFAULT '0',
  `category_id` int DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `movie_slider_tagline` varchar(255) DEFAULT NULL,
  `select_quality` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT '1080p',
  `imdb_score` decimal(3,1) DEFAULT NULL,
  `movie_range` int DEFAULT NULL,
  `language` varchar(50) DEFAULT 'English',
  `primary_image_url` varchar(255) DEFAULT NULL,
  `primary_url` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`media_id`),
  KEY `category_id` (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=22 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `media`
--

INSERT INTO `media` (`media_id`, `title`, `description`, `subtitle`, `production`, `director`, `release_date`, `visible`, `age_limit`, `num_views`, `category_id`, `created_at`, `updated_at`, `movie_slider_tagline`, `select_quality`, `imdb_score`, `movie_range`, `language`, `primary_image_url`, `primary_url`) VALUES
(1, 'Inception', 'A mind-bending thriller about dreams within dreams.', NULL, 'Warner Bros.', 'Christopher Nolan', '2010-07-16', 1, 13, 0, 1, '2024-12-27 15:48:45', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://image.tmdb.org/t/p/original/wZGlaMxBAjCIYLzyDWvocaoNooZ.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-22452024-CBC7-4370-BDC7-884274629358.mp4'),
(2, 'Stranger Things', 'A group of kids uncover supernatural secrets in a small town.', NULL, 'Netflix', 'The Duffer Brothers', '2016-07-15', 1, 16, 0, 2, '2024-12-27 15:48:45', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://th.bing.com/th/id/OIP.WnAMMuI8YKDz5UxkdoM05QAAAA?rs=1&pid=ImgDetMain', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(3, 'The Joe Rogan Experience', 'A podcast where Joe Rogan interviews celebrities, experts, and more.', NULL, 'Spotify', 'Joe Rogan', '2009-12-24', 1, NULL, 0, 3, '2024-12-27 15:48:45', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://image.tmdb.org/t/p/original/kY2c7wKgOfQjvbqe7yVzLTYkxJO.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(4, 'The Dark Knight', 'Batman faces his most dangerous adversary yet, the Joker.', NULL, 'Warner Bros.', 'Christopher Nolan', '2008-07-18', 1, 13, 0, 1, '2025-01-11 14:03:37', '2025-01-11 16:40:42', 'The Dark Knight Rises', '1080p', 9.0, NULL, 'English', 'https://image.tmdb.org/t/p/original/wZGlaMxBAjCIYLzyDWvocaoNooZ.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-22452024-CBC7-4370-BDC7-884274629358.mp4'),
(5, 'Avengers: Endgame', 'The Avengers attempt to reverse the damage caused by Thanos in the previous movie.', '', 'Marvel Studios', 'Anthony Russo, Joe Russo', '2019-04-26', 1, 13, 0, 1, '2025-01-11 14:03:37', '2025-02-15 17:30:02', '', '', 8.4, 0, 'English', 'https://image.tmdb.org/t/p/original/wZGlaMxBAjCIYLzyDWvocaoNooZ.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(6, 'The Matrix', 'A hacker learns that the world is a simulated reality controlled by machines.', NULL, 'Warner Bros.', 'Lana Wachowski, Lilly Wachowski', '1999-03-31', 1, 16, 0, 1, '2025-01-11 14:03:37', '2025-01-11 16:40:42', 'The Truth Awaits', '1080p', 8.7, NULL, 'English', 'https://image.tmdb.org/t/p/original/wZGlaMxBAjCIYLzyDWvocaoNooZ.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-CB6F7C0E-6CA5-451C-BEE0-9E151EBF7C19.mp4'),
(7, 'Titanic', 'A love story unfolds aboard the doomed RMS Titanic.', NULL, 'Paramount Pictures', 'James Cameron', '1997-12-19', 1, 12, 0, 1, '2025-01-11 14:03:37', '2025-01-11 16:40:42', 'Love Knows No Boundaries', '1080p', 7.8, NULL, 'English', 'https://image.tmdb.org/t/p/original/wZGlaMxBAjCIYLzyDWvocaoNooZ.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(9, 'The Joe Rogan Experience', 'A podcast where Joe Rogan interviews celebrities, experts, and more.', NULL, 'Spotify', 'Joe Rogan', '2009-12-24', 1, NULL, 0, 3, '2025-01-11 14:04:07', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://image.tmdb.org/t/p/original/kY2c7wKgOfQjvbqe7yVzLTYkxJO.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(10, 'Serial', 'A true crime podcast exploring real-life investigations in a documentary format.', NULL, 'This American Life', 'Sarah Koenig', '2014-10-03', 1, NULL, 0, 3, '2025-01-11 14:04:07', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://image.tmdb.org/t/p/original/kY2c7wKgOfQjvbqe7yVzLTYkxJO.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(11, 'TED Talks Daily', 'Inspiring and thought-provoking talks from leading thinkers around the world.', NULL, 'TED', 'Various', '2006-06-27', 1, NULL, 0, 3, '2025-01-11 14:04:07', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://image.tmdb.org/t/p/original/kY2c7wKgOfQjvbqe7yVzLTYkxJO.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(12, 'My Favorite Murder', 'A podcast where hosts discuss murder cases, both solved and unsolved.', NULL, 'Exactly Right', 'Karen Kilgariff, Georgia Hardstark', '2016-01-01', 1, NULL, 0, 3, '2025-01-11 14:04:07', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://image.tmdb.org/t/p/original/kY2c7wKgOfQjvbqe7yVzLTYkxJO.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(13, 'The Daily', 'A daily news podcast by The New York Times covering current events and analysis.', NULL, 'The New York Times', 'Michael Barbaro', '2017-01-01', 1, NULL, 0, 3, '2025-01-11 14:04:07', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://image.tmdb.org/t/p/original/kY2c7wKgOfQjvbqe7yVzLTYkxJO.jpg', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(14, 'Stranger', 'test test test test test test test test', '', 'Netflix', 'The Duffer Brothers', '2016-07-15', 1, 16, 0, 2, '2025-01-11 14:36:43', '2025-02-15 17:58:16', '', '', 0.0, 0, 'english', 'https://th.bing.com/th/id/OIP.WnAMMuI8YKDz5UxkdoM05QAAAA?rs=1&pid=ImgDetMain', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(15, 'Breaking Bad', 'A high school chemistry teacher turned meth manufacturer fights for survival.', '', 'AMC', 'Vince Gilligan', '2008-01-20', 1, 18, 0, 2, '2025-01-11 14:36:43', '2025-02-13 04:15:53', '', '', 0.0, 0, 'francais', 'https://th.bing.com/th/id/OIP.WnAMMuI8YKDz5UxkdoM05QAAAA?rs=1&pid=ImgDetMain', 'https://studx.fr/wp-content/uploads/2025/01/video-output-CB6F7C0E-6CA5-451C-BEE0-9E151EBF7C19.mp4'),
(16, 'The Witcher', 'A monster hunter struggles to find his place in a medieval-inspired world.', NULL, 'Netflix', 'Lauren Schmidt Hissrich', '2019-12-20', 1, 16, 0, 2, '2025-01-11 14:36:43', '2025-01-11 16:40:42', NULL, '1080p', NULL, 0, 'English', 'https://th.bing.com/th/id/OIP.WnAMMuI8YKDz5UxkdoM05QAAAA?rs=1&pid=ImgDetMain', 'https://studx.fr/wp-content/uploads/2025/01/video-output-68B5D8C0-991E-41BA-B0D1-B1A6EAF29DC4.mp4'),
(17, 'Friends', 'Six friends navigate life and love in New York City.', NULL, 'NBC', 'David Crane, Marta Kauffman', '1994-09-22', 1, 12, 0, 2, '2025-01-11 14:36:43', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://th.bing.com/th/id/OIP.WnAMMuI8YKDz5UxkdoM05QAAAA?rs=1&pid=ImgDetMain', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(18, 'The Mandalorian', 'A lone bounty hunter embarks on a mission to protect a mysterious child.', NULL, 'Disney+', 'Jon Favreau', '2019-11-12', 1, 12, 0, 2, '2025-01-11 14:36:43', '2025-01-11 16:40:42', NULL, '1080p', NULL, NULL, 'English', 'https://th.bing.com/th/id/OIP.WnAMMuI8YKDz5UxkdoM05QAAAA?rs=1&pid=ImgDetMain', 'https://studx.fr/wp-content/uploads/2025/01/video-output-D6D5E037-593D-4262-B844-3B8876C4046C.mp4'),
(21, 'testajout', 'ceci est un test', 'test01', 'toi', 'toi', '2025-01-14', 0, 20, 0, 3, '2025-02-15 20:04:27', '2025-02-15 21:37:36', '', '', 0.0, 50, 'francais', 'https://th.bing.com/th/id/OIP.WnAMMuI8YKDz5UxkdoM05QAAAA?rs=1&pid=ImgDetMain', 'https://studx.fr/wp-content/uploads/2025/01/video-output-CB6F7C0E-6CA5-451C-BEE0-9E151EBF7C19.mp4');

-- --------------------------------------------------------

--
-- Structure de la table `media_categories`
--

DROP TABLE IF EXISTS `media_categories`;
CREATE TABLE IF NOT EXISTS `media_categories` (
  `category_id` int NOT NULL AUTO_INCREMENT,
  `category_name` varchar(200) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL DEFAULT 'film',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`category_id`)
) ENGINE=InnoDB AUTO_INCREMENT=7 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `media_categories`
--

INSERT INTO `media_categories` (`category_id`, `category_name`, `created_at`) VALUES
(1, 'film', '2024-12-27 15:48:44'),
(2, 'serie', '2024-12-27 15:48:44'),
(3, 'podcast', '2024-12-27 15:48:44');

-- --------------------------------------------------------

--
-- Structure de la table `media_genres`
--

DROP TABLE IF EXISTS `media_genres`;
CREATE TABLE IF NOT EXISTS `media_genres` (
  `media_id` int NOT NULL,
  `genre_id` int NOT NULL,
  PRIMARY KEY (`media_id`,`genre_id`),
  KEY `genre_id` (`genre_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `media_genres`
--

INSERT INTO `media_genres` (`media_id`, `genre_id`) VALUES
(1, 1),
(4, 1),
(2, 2),
(7, 2),
(4, 3),
(7, 3),
(3, 4),
(6, 4),
(7, 6),
(1, 7),
(4, 7),
(6, 7),
(2, 8),
(3, 9),
(6, 9);

-- --------------------------------------------------------

--
-- Structure de la table `media_logs`
--

DROP TABLE IF EXISTS `media_logs`;
CREATE TABLE IF NOT EXISTS `media_logs` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `media_id` int NOT NULL,
  `action` enum('create','update','delete') NOT NULL,
  `action_date` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `old_data` text,
  `new_data` text,
  `user_id` int DEFAULT NULL,
  PRIMARY KEY (`log_id`),
  KEY `media_id` (`media_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- --------------------------------------------------------

--
-- Structure de la table `profiles`
--

DROP TABLE IF EXISTS `profiles`;
CREATE TABLE IF NOT EXISTS `profiles` (
  `profile_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `profile_name` varchar(50) NOT NULL,
  `kids` tinyint(1) DEFAULT '0',
  `connected` tinyint(1) DEFAULT '0',
  `profile_image` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci DEFAULT 'assets/images/profiles/profil_default.jpg',
  PRIMARY KEY (`profile_id`),
  KEY `user_id` (`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `profiles`
--

INSERT INTO `profiles` (`profile_id`, `user_id`, `profile_name`, `kids`, `connected`, `profile_image`) VALUES
(1, 1, 'John Profile', 0, 0, 'assets/images/profiles/profil_default.jpg'),
(2, 1, 'Kids Profile', 1, 0, 'assets/images/profiles/profil_default_kids.jpg'),
(3, 1, 'Jane Profile', 0, 0, 'assets/images/profiles/profil_default.jpg'),
(4, 1, 'Work Profile', 0, 0, 'assets/images/profiles/profil_default.jpg'),
(5, 10, 'Kids', 1, 1, 'assets/images/profiles/profil_default_kids.jpg'),
(6, 10, 'ttt', 0, 1, 'assets/images/profiles/profil7.jpg'),
(7, 10, 'test2', 0, 0, 'assets/images/profiles/profil_default.jpg'),
(8, 10, 'Profile 3', 0, 1, 'assets/images/profiles/profil_default.jpg'),
(9, 11, 'Kids', 1, 0, 'assets/images/profiles/profil_default_kids.jpg'),
(10, 11, 'Profile 1', 0, 0, 'assets/images/profiles/profil_default.jpg'),
(11, 11, 'Profile 2', 0, 0, 'assets/images/profiles/profil_default.jpg'),
(12, 11, 'Profile 3', 0, 0, 'assets/images/profiles/profil_default.jpg');

-- --------------------------------------------------------

--
-- Structure de la table `seasons`
--

DROP TABLE IF EXISTS `seasons`;
CREATE TABLE IF NOT EXISTS `seasons` (
  `season_id` int NOT NULL AUTO_INCREMENT,
  `media_id` int NOT NULL,
  `season_number` int NOT NULL,
  `title` varchar(255) DEFAULT NULL,
  `description` text,
  `release_date` date DEFAULT NULL,
  PRIMARY KEY (`season_id`),
  KEY `media_id` (`media_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `seasons`
--

INSERT INTO `seasons` (`season_id`, `media_id`, `season_number`, `title`, `description`, `release_date`) VALUES
(1, 14, 1, 'Season 1', 'The beginning of the Crown and Elizabeth II’s reign.', '2016-11-04'),
(2, 14, 2, 'Season 2', 'The continuation of Elizabeth’s reign and political challenges.', '2017-12-08');

-- --------------------------------------------------------

--
-- Structure de la table `users`
--

DROP TABLE IF EXISTS `users`;
CREATE TABLE IF NOT EXISTS `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` enum('admin','employee','client') NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `users`
--

INSERT INTO `users` (`user_id`, `email`, `password`, `role`, `created_at`, `updated_at`) VALUES
(1, 'test@gmail.com', '$2y$10$WgoSXxu7fLM78ilBht1dGOYSmSPH7w0E1/dgJxFzAJdZiz.0iPDai', 'client', '2025-01-05 14:00:29', '2025-01-11 14:51:28'),
(8, 'mansourdjamil14@gmail.com', '$2y$10$Y8oLcU.1HiK61lVmfOOIt.8aP/kkjzID.9FljWRKystwCCb3i9v6u', 'client', '2025-01-13 17:50:22', '2025-01-13 17:50:22'),
(9, 'mansourdjamil@gmail.com', '$2y$10$PdM2yGVHK2HUS3sgsBILWutd1cgY1pJe8K0sK1AH2cN7Cap06Q4cm', 'client', '2025-01-13 19:09:07', '2025-01-13 19:09:07'),
(10, 'admin@admin.ad', '$2y$10$wFgY8Hq7Tkr9GvStXxg0COuq1sCrf4hKMgA8GEkh1iXAOVXPfArSy', 'client', '2025-01-14 07:37:56', '2025-01-15 09:42:21'),
(11, 'mansourdjamil1@gmail.com', '$2y$10$3Zgjg9DtldqvI/0SLO1axOvqeuPr4IUEpx1klD/Poqy/daE5Zygni', 'client', '2025-01-14 12:03:50', '2025-01-14 12:03:50');

-- --------------------------------------------------------

--
-- Structure de la table `watchlist`
--

DROP TABLE IF EXISTS `watchlist`;
CREATE TABLE IF NOT EXISTS `watchlist` (
  `watchlist_id` int NOT NULL AUTO_INCREMENT,
  `profile_id` int NOT NULL,
  `media_id` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`watchlist_id`),
  KEY `profile_id` (`profile_id`),
  KEY `media_id` (`media_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Déchargement des données de la table `watchlist`
--

INSERT INTO `watchlist` (`watchlist_id`, `profile_id`, `media_id`, `created_at`) VALUES
(10, 6, 14, '2025-02-01 17:00:14'),
(11, 6, 16, '2025-02-11 16:14:37');

-- --------------------------------------------------------

--
-- Contraintes pour les tables déchargées
--

--
-- Contraintes pour la table `favorites`
--
ALTER TABLE `favorites`
  ADD CONSTRAINT `favorites_ibfk_1` FOREIGN KEY (`profile_id`) REFERENCES `profiles` (`profile_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `favorites_ibfk_2` FOREIGN KEY (`media_id`) REFERENCES `media` (`media_id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `likes`
--
ALTER TABLE `likes`
  ADD CONSTRAINT `likes_ibfk_1` FOREIGN KEY (`profile_id`) REFERENCES `profiles` (`profile_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `likes_ibfk_2` FOREIGN KEY (`media_id`) REFERENCES `media` (`media_id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `media`
--
ALTER TABLE `media`
  ADD CONSTRAINT `media_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `media_categories` (`category_id`) ON DELETE SET NULL;

--
-- Contraintes pour la table `media_genres`
--
ALTER TABLE `media_genres`
  ADD CONSTRAINT `media_genres_ibfk_1` FOREIGN KEY (`media_id`) REFERENCES `media` (`media_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `media_genres_ibfk_2` FOREIGN KEY (`genre_id`) REFERENCES `genres` (`genre_id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `media_logs`
--
ALTER TABLE `media_logs`
  ADD CONSTRAINT `media_logs_ibfk_1` FOREIGN KEY (`media_id`) REFERENCES `media` (`media_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `media_logs_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Contraintes pour la table `watchlist`
--
ALTER TABLE `watchlist`
  ADD CONSTRAINT `watchlist_ibfk_1` FOREIGN KEY (`profile_id`) REFERENCES `profiles` (`profile_id`) ON DELETE CASCADE,
  ADD CONSTRAINT `watchlist_ibfk_2` FOREIGN KEY (`media_id`) REFERENCES `media` (`media_id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
