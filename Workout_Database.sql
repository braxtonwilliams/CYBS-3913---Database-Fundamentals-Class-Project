-- MariaDB dump 10.19  Distrib 10.4.28-MariaDB, for osx10.10 (x86_64)
--
-- Host: localhost    Database: Workout_Database
-- ------------------------------------------------------
-- Server version	10.4.28-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `Workout_Database`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `Workout_Database` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci */;

USE `Workout_Database`;

--
-- Table structure for table `Bodyweight_History`
--

DROP TABLE IF EXISTS `Bodyweight_History`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Bodyweight_History` (
  `record_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `weight_pounds` decimal(6,2) NOT NULL,
  `recorded_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`record_id`),
  KEY `idx_bw_user_date` (`user_id`,`recorded_at`),
  CONSTRAINT `bodyweight_history_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `Users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `CONSTRAINT_1` CHECK (`weight_pounds` > 0),
  CONSTRAINT `chk_positive_bodyweight` CHECK (`weight_pounds` >= 0),
  CONSTRAINT `chk_bw_weight` CHECK (`weight_pounds` > 0 and `weight_pounds` <= 1500)
) ENGINE=InnoDB AUTO_INCREMENT=543 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Bodyweight_History`
--

LOCK TABLES `Bodyweight_History` WRITE;
/*!40000 ALTER TABLE `Bodyweight_History` DISABLE KEYS */;
INSERT INTO `Bodyweight_History` VALUES (1,9,144.40,'2026-08-16 00:00:00'),(2,9,143.20,'2026-08-17 00:00:00'),(3,9,142.80,'2026-08-18 00:00:00'),(4,9,142.40,'2026-08-19 00:00:00'),(5,9,142.60,'2026-08-20 00:00:00'),(6,9,140.60,'2026-08-21 00:00:00'),(7,9,143.20,'2026-08-22 00:00:00'),(8,9,142.40,'2026-08-23 00:00:00'),(9,9,142.40,'2026-08-25 00:00:00'),(10,9,142.80,'2026-08-26 00:00:00'),(11,9,141.40,'2026-08-27 00:00:00'),(12,9,142.00,'2026-08-28 00:00:00'),(13,9,141.40,'2026-08-29 00:00:00'),(14,9,141.80,'2026-08-30 00:00:00'),(15,9,142.20,'2026-08-31 00:00:00'),(16,9,140.60,'2026-08-31 00:00:00'),(17,9,141.00,'2026-09-01 00:00:00'),(18,9,140.00,'2026-09-02 00:00:00'),(19,9,140.20,'2026-09-03 00:00:00'),(20,9,140.00,'2026-09-08 00:00:00'),(21,9,138.80,'2026-09-08 00:00:00'),(22,9,138.80,'2026-09-09 00:00:00'),(23,9,140.20,'2026-09-10 00:00:00'),(24,9,140.20,'2026-09-11 00:00:00'),(25,9,140.20,'2026-09-12 00:00:00'),(26,9,139.60,'2026-09-13 00:00:00'),(27,9,138.60,'2026-09-14 00:00:00'),(28,9,140.00,'2026-09-15 00:00:00'),(29,9,139.80,'2026-09-16 00:00:00'),(30,9,140.40,'2026-09-17 00:00:00'),(31,9,138.60,'2026-09-22 00:00:00'),(32,9,139.60,'2026-09-24 00:00:00'),(33,9,140.80,'2026-09-25 00:00:00'),(34,9,139.40,'2026-09-26 00:00:00'),(35,9,137.80,'2026-09-27 00:00:00'),(36,9,138.00,'2026-09-28 00:00:00'),(37,9,138.80,'2026-09-29 00:00:00'),(38,9,138.00,'2026-09-30 00:00:00'),(39,9,138.40,'2026-10-01 00:00:00'),(40,9,139.80,'2026-10-06 00:00:00'),(41,9,138.60,'2026-10-07 00:00:00'),(42,9,138.40,'2026-10-08 00:00:00'),(43,9,135.20,'2026-10-13 00:00:00'),(44,9,138.40,'2026-10-19 09:27:00'),(45,9,137.60,'2026-10-19 12:49:00'),(46,9,137.20,'2026-10-20 00:00:00'),(47,9,137.00,'2026-10-21 00:00:00'),(48,9,137.20,'2026-10-22 00:00:00'),(49,9,137.80,'2026-11-02 00:00:00'),(50,9,138.00,'2026-11-03 00:00:00'),(51,9,135.00,'2026-11-04 00:00:00'),(52,9,135.00,'2026-11-05 00:00:00'),(53,9,136.00,'2026-11-06 00:00:00'),(54,9,135.80,'2026-11-07 00:00:00'),(55,9,137.00,'2026-11-08 00:00:00'),(56,9,135.60,'2026-11-09 00:00:00'),(57,9,135.40,'2026-11-10 00:00:00'),(529,5,192.00,'2026-12-01 01:09:21'),(530,1,174.00,'2026-01-10 09:00:00'),(531,2,128.00,'2026-01-15 09:00:00'),(532,3,178.00,'2026-02-01 09:00:00'),(533,4,136.00,'2026-02-05 09:00:00'),(534,6,155.00,'2026-02-20 09:00:00'),(535,7,168.00,'2026-03-01 09:00:00'),(536,8,142.00,'2026-03-10 09:00:00'),(537,10,176.00,'2026-12-01 09:00:00'),(539,10,172.00,'2026-12-02 15:03:26'),(541,5,187.00,'2026-12-03 15:24:17'),(542,19,180.00,'2026-12-03 15:29:46');
/*!40000 ALTER TABLE `Bodyweight_History` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER prevent_future_bodyweight_insert
BEFORE INSERT ON Bodyweight_History
FOR EACH ROW
BEGIN
    IF NEW.recorded_at > NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bodyweight records cannot have a future date.';
    END IF;

    IF NEW.weight_pounds < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bodyweight cannot be negative.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER prevent_future_bodyweight_update
BEFORE UPDATE ON Bodyweight_History
FOR EACH ROW
BEGIN
    IF NEW.recorded_at > NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bodyweight records cannot have a future date.';
    END IF;

    IF NEW.weight_pounds < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bodyweight cannot be negative.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `Exercise_Muscles`
--

DROP TABLE IF EXISTS `Exercise_Muscles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Exercise_Muscles` (
  `exercise_id` int(11) NOT NULL,
  `muscle_id` int(11) NOT NULL,
  `muscle_role` varchar(20) NOT NULL,
  PRIMARY KEY (`exercise_id`,`muscle_id`),
  KEY `muscle_id` (`muscle_id`),
  CONSTRAINT `exercise_muscles_ibfk_1` FOREIGN KEY (`exercise_id`) REFERENCES `Exercises` (`exercise_id`) ON DELETE CASCADE,
  CONSTRAINT `exercise_muscles_ibfk_2` FOREIGN KEY (`muscle_id`) REFERENCES `Muscles` (`muscle_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_em_role` CHECK (`muscle_role` in ('Primary','Secondary','Stabilizer'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Exercise_Muscles`
--

LOCK TABLES `Exercise_Muscles` WRITE;
/*!40000 ALTER TABLE `Exercise_Muscles` DISABLE KEYS */;
INSERT INTO `Exercise_Muscles` VALUES (1,1,'Primary'),(1,4,'Secondary'),(1,5,'Secondary'),(2,1,'Primary'),(2,4,'Secondary'),(2,5,'Secondary'),(3,2,'Primary'),(3,3,'Secondary'),(3,12,'Stabilizer'),(4,2,'Primary'),(4,3,'Secondary'),(4,12,'Stabilizer'),(5,4,'Primary'),(6,3,'Primary'),(7,6,'Stabilizer'),(7,8,'Secondary'),(7,9,'Primary'),(7,10,'Secondary'),(8,8,'Secondary'),(8,9,'Primary'),(8,10,'Secondary'),(9,8,'Secondary'),(9,9,'Primary'),(9,10,'Secondary'),(10,8,'Secondary'),(10,10,'Primary'),(10,12,'Secondary'),(11,4,'Secondary'),(11,5,'Primary'),(12,11,'Primary');
/*!40000 ALTER TABLE `Exercise_Muscles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Exercises`
--

DROP TABLE IF EXISTS `Exercises`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Exercises` (
  `exercise_id` int(11) NOT NULL AUTO_INCREMENT,
  `exercise_name` varchar(100) NOT NULL,
  `equipment_type` varchar(50) NOT NULL,
  `movement_type` varchar(20) NOT NULL,
  `description` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`exercise_id`),
  UNIQUE KEY `uq_exercise_name` (`exercise_name`),
  CONSTRAINT `chk_exercises_movement` CHECK (`movement_type` in ('Bilateral','Unilateral')),
  CONSTRAINT `chk_exercises_equipment` CHECK (`equipment_type` in ('Barbell','Dumbbell','Cable','Machine','Bodyweight','Kettlebell','Band','Other')),
  CONSTRAINT `chk_exercises_name` CHECK (char_length(trim(`exercise_name`)) > 0)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Exercises`
--

LOCK TABLES `Exercises` WRITE;
/*!40000 ALTER TABLE `Exercises` DISABLE KEYS */;
INSERT INTO `Exercises` VALUES (1,'Barbell Bench Press','Barbell','Bilateral','Barbell press performed on a flat bench'),(2,'Dumbbell Bench Press','Dumbbell','Bilateral','Chest press performed with two dumbbells'),(3,'Single Arm Dumbbell Row','Dumbbell','Unilateral','Back exercise performed one arm at a time'),(4,'Pull Up','Bodyweight','Bilateral','Bodyweight vertical pulling exercise'),(5,'Cable Tricep Pushdown','Cable','Bilateral','Cable exercise targeting the triceps'),(6,'Dumbbell Bicep Curl','Dumbbell','Bilateral','Dumbbell curl targeting the biceps'),(7,'Barbell Back Squat','Barbell','Bilateral','Barbell squat performed with the bar across the upper back'),(8,'Bulgarian Split Squat','Dumbbell','Unilateral','Single-leg squat variation'),(9,'Leg Press','Machine','Bilateral','Machine-based lower body pressing exercise'),(10,'Romanian Deadlift','Barbell','Bilateral','Hip-hinge movement targeting the posterior chain'),(11,'Dumbbell Shoulder Press','Dumbbell','Bilateral','Overhead pressing movement using dumbbells'),(12,'Standing Calf Raise','Machine','Bilateral','Standing exercise targeting the calf muscles');
/*!40000 ALTER TABLE `Exercises` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Muscles`
--

DROP TABLE IF EXISTS `Muscles`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Muscles` (
  `muscle_id` int(11) NOT NULL AUTO_INCREMENT,
  `muscle_name` varchar(100) NOT NULL,
  `common_name` varchar(100) DEFAULT NULL,
  `body_region` varchar(20) NOT NULL,
  PRIMARY KEY (`muscle_id`),
  UNIQUE KEY `muscle_name` (`muscle_name`),
  CONSTRAINT `chk_muscles_region` CHECK (`body_region` in ('Upper','Core','Lower'))
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Muscles`
--

LOCK TABLES `Muscles` WRITE;
/*!40000 ALTER TABLE `Muscles` DISABLE KEYS */;
INSERT INTO `Muscles` VALUES (1,'Pectoralis Major','Chest','Upper'),(2,'Latissimus Dorsi','Lats','Upper'),(3,'Biceps Brachii','Biceps','Upper'),(4,'Triceps Brachii','Triceps','Upper'),(5,'Deltoid','Shoulders','Upper'),(6,'Rectus Abdominis','Abs','Core'),(7,'Obliques','Obliques','Core'),(8,'Gluteus Maximus','Glutes','Lower'),(9,'Quadriceps Femoris','Quads','Lower'),(10,'Hamstrings','Hamstrings','Lower'),(11,'Gastrocnemius','Calves','Lower'),(12,'Erector Spinae','Lower Back','Core');
/*!40000 ALTER TABLE `Muscles` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `Session_Sets`
--

DROP TABLE IF EXISTS `Session_Sets`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Session_Sets` (
  `set_id` int(11) NOT NULL AUTO_INCREMENT,
  `session_id` int(11) NOT NULL,
  `exercise_id` int(11) NOT NULL,
  `set_number` int(11) NOT NULL,
  `weight` decimal(6,2) NOT NULL,
  `reps` int(11) NOT NULL,
  `submitted_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`set_id`),
  UNIQUE KEY `uq_set_per_exercise` (`session_id`,`exercise_id`,`set_number`),
  KEY `idx_sets_exercise_time` (`exercise_id`,`submitted_at`),
  CONSTRAINT `session_sets_ibfk_1` FOREIGN KEY (`session_id`) REFERENCES `Sessions` (`session_id`) ON DELETE CASCADE,
  CONSTRAINT `session_sets_ibfk_2` FOREIGN KEY (`exercise_id`) REFERENCES `Exercises` (`exercise_id`) ON DELETE CASCADE,
  CONSTRAINT `chk_positive_reps` CHECK (`reps` > 0),
  CONSTRAINT `chk_positive_set_number` CHECK (`set_number` > 0),
  CONSTRAINT `chk_sets_values` CHECK (`weight` >= 0 and `weight` <= 2000 and `reps` > 0 and `reps` <= 1000 and `set_number` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=3661 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Session_Sets`
--

LOCK TABLES `Session_Sets` WRITE;
/*!40000 ALTER TABLE `Session_Sets` DISABLE KEYS */;
INSERT INTO `Session_Sets` VALUES (1,1,1,1,185.00,10,'2026-09-01 18:10:00'),(2,1,1,2,185.00,9,'2026-09-01 18:14:00'),(3,1,1,3,175.00,10,'2026-09-01 18:18:00'),(4,1,6,1,30.00,12,'2026-09-01 18:35:00'),(5,1,6,2,30.00,10,'2026-09-01 18:38:00'),(6,1,6,3,25.00,12,'2026-09-01 18:42:00'),(7,2,7,1,135.00,10,'2026-09-01 18:25:00'),(8,2,7,2,135.00,10,'2026-09-01 18:29:00'),(9,2,7,3,145.00,8,'2026-09-01 18:34:00'),(10,2,10,1,115.00,10,'2026-09-01 18:50:00'),(11,2,10,2,115.00,10,'2026-09-01 18:54:00'),(12,2,10,3,125.00,8,'2026-09-01 18:58:00'),(13,3,11,1,40.00,10,'2026-09-02 17:40:00'),(14,3,11,2,40.00,9,'2026-09-02 17:44:00'),(18,7,4,1,45.00,4,'2026-12-01 00:07:10'),(19,7,4,2,45.00,3,'2026-12-01 00:07:28'),(20,7,4,3,35.00,7,'2026-12-01 00:07:39'),(3627,412,1,1,150.00,5,'2026-12-01 01:11:51'),(3628,412,1,2,150.00,5,'2026-12-01 01:12:01'),(3629,412,1,3,150.00,4,'2026-12-01 01:12:05'),(3630,412,5,1,80.00,7,'2026-12-01 01:12:20'),(3631,412,5,2,80.00,5,'2026-12-01 01:12:25'),(3632,412,5,3,80.00,2,'2026-12-01 01:12:28'),(3634,413,4,2,35.00,8,'2026-12-01 01:25:47'),(3635,413,4,3,45.00,4,'2026-12-01 01:25:53'),(3636,413,6,1,30.00,8,'2026-12-01 01:26:22'),(3638,413,6,3,30.00,8,'2026-12-01 01:26:24'),(3639,413,6,4,30.00,8,'2026-12-01 01:26:34'),(3645,413,4,1,135.40,18,'2026-12-01 01:25:40'),(3646,420,4,1,178.00,10,'2026-09-02 18:05:00'),(3647,420,4,2,178.00,8,'2026-09-02 18:12:00'),(3648,420,4,3,178.00,7,'2026-09-02 18:18:00'),(3649,421,1,1,225.00,4,'2026-12-02 15:04:24'),(3650,421,1,2,225.00,3,'2026-12-02 15:04:39'),(3651,421,1,3,205.00,6,'2026-12-02 15:04:51'),(3652,421,5,1,80.00,8,'2026-12-02 15:05:04'),(3653,421,4,1,172.00,15,'2026-12-02 15:05:26'),(3654,421,4,2,217.00,4,'2026-12-02 15:05:38'),(3657,422,1,1,160.00,4,'2026-12-03 15:26:25'),(3658,422,1,2,160.00,2,'2026-12-03 15:26:36'),(3659,422,1,3,150.00,5,'2026-12-03 15:26:48'),(3660,422,5,1,85.00,7,'2026-12-03 15:27:00');
/*!40000 ALTER TABLE `Session_Sets` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER prevent_future_session_sets_insert
BEFORE INSERT ON Session_Sets
FOR EACH ROW
BEGIN
    IF NEW.submitted_at > NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Submission dates cannot be in the future.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER validate_session_set_insert
BEFORE INSERT ON Session_Sets
FOR EACH ROW
BEGIN
    DECLARE workout_start DATETIME;
    DECLARE workout_end DATETIME;

    -- Reps and set number must be positive
    IF NEW.reps <= 0 OR NEW.set_number <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Reps and set number must be greater than zero.';
    END IF;

    -- Retrieve the associated workout session
    SELECT session_start, session_end
    INTO workout_start, workout_end
    FROM Sessions
    WHERE session_id = NEW.session_id;

    -- Ensure the set was submitted during the workout
    IF NEW.submitted_at < workout_start
       OR (workout_end IS NOT NULL AND NEW.submitted_at > workout_end) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Set submission must fall within its workout session.';

    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER prevent_future_session_sets_update
BEFORE UPDATE ON Session_Sets
FOR EACH ROW
BEGIN
    IF NEW.submitted_at > NOW() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Submission dates cannot be in the future.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER validate_session_set_update
BEFORE UPDATE ON Session_Sets
FOR EACH ROW
BEGIN
    DECLARE workout_start DATETIME;
    DECLARE workout_end DATETIME;

    -- Reps and set number must be positive
    IF NEW.reps <= 0 OR NEW.set_number <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Reps and set number must be greater than zero.';
    END IF;

    -- Retrieve the associated workout session
    SELECT session_start, session_end
    INTO workout_start, workout_end
    FROM Sessions
    WHERE session_id = NEW.session_id;

    -- Ensure the set was submitted during the workout
    IF NEW.submitted_at < workout_start
       OR (workout_end IS NOT NULL AND NEW.submitted_at > workout_end) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Set submission must fall within its workout session.';

    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `Sessions`
--

DROP TABLE IF EXISTS `Sessions`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Sessions` (
  `session_id` int(11) NOT NULL AUTO_INCREMENT,
  `user_id` int(11) NOT NULL,
  `session_start` datetime NOT NULL DEFAULT current_timestamp(),
  `session_end` datetime DEFAULT NULL,
  `session_status` varchar(20) NOT NULL DEFAULT 'Active',
  PRIMARY KEY (`session_id`),
  KEY `idx_sessions_user_start` (`user_id`,`session_start`),
  KEY `idx_sessions_status_end` (`session_status`,`session_end`),
  KEY `idx_sessions_start` (`session_start`),
  CONSTRAINT `sessions_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `Users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_sessions_status` CHECK (`session_status` in ('Active','Completed')),
  CONSTRAINT `chk_sessions_end_consistency` CHECK (`session_status` = 'Active' and `session_end` is null or `session_status` = 'Completed' and `session_end` is not null)
) ENGINE=InnoDB AUTO_INCREMENT=423 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Sessions`
--

LOCK TABLES `Sessions` WRITE;
/*!40000 ALTER TABLE `Sessions` DISABLE KEYS */;
INSERT INTO `Sessions` VALUES (1,1,'2026-09-01 18:00:00','2026-09-01 19:05:00','Completed'),(2,2,'2026-09-01 18:15:00','2026-09-01 19:20:00','Completed'),(3,1,'2026-09-02 17:30:00','2026-09-02 17:49:00','Completed'),(7,10,'2026-12-01 00:06:48','2026-12-01 00:18:15','Completed'),(412,5,'2026-12-01 01:11:02','2026-12-01 01:12:33','Completed'),(413,9,'2026-12-01 01:24:56','2026-12-01 01:26:56','Completed'),(420,3,'2026-09-02 18:00:00','2026-09-02 18:23:00','Completed'),(421,10,'2026-12-02 15:04:05','2026-12-02 15:05:48','Completed'),(422,5,'2026-12-03 15:25:30','2026-12-03 15:27:08','Completed');
/*!40000 ALTER TABLE `Sessions` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER prevent_future_sessions_insert
BEFORE INSERT ON Sessions
FOR EACH ROW
BEGIN
    IF NEW.session_start > NOW()
       OR (NEW.session_end IS NOT NULL AND NEW.session_end > NOW()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Workout session dates cannot be in the future.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER validate_session_insert
BEFORE INSERT ON Sessions
FOR EACH ROW
BEGIN
    IF NEW.session_end IS NOT NULL
       AND NEW.session_end < NEW.session_start THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Session end cannot be before session start.';

    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER validate_session_rules_insert BEFORE INSERT ON Sessions FOR EACH ROW
BEGIN
    DECLARE v_end DATETIME;
    SET v_end = COALESCE(NEW.session_end, '9999-12-31 00:00:00');

    IF NEW.session_end IS NOT NULL
       AND TIMESTAMPDIFF(MINUTE, NEW.session_start, NEW.session_end) > 720 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A workout session cannot last longer than 12 hours.';
    END IF;

    IF EXISTS (SELECT 1 FROM Sessions s
               WHERE s.user_id = NEW.user_id
                 AND s.session_start < v_end
                 AND COALESCE(s.session_end, '9999-12-31 00:00:00') > NEW.session_start) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This workout overlaps another session for the same user.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER prevent_future_sessions_update
BEFORE UPDATE ON Sessions
FOR EACH ROW
BEGIN
    IF NEW.session_start > NOW()
       OR (NEW.session_end IS NOT NULL AND NEW.session_end > NOW()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Workout session dates cannot be in the future.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER validate_session_update
BEFORE UPDATE ON Sessions
FOR EACH ROW
BEGIN
    IF NEW.session_end IS NOT NULL
       AND NEW.session_end < NEW.session_start THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Session end cannot be before session start.';

    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER validate_session_rules_update BEFORE UPDATE ON Sessions FOR EACH ROW
BEGIN
    DECLARE v_end DATETIME;
    SET v_end = COALESCE(NEW.session_end, '9999-12-31 00:00:00');

    IF NEW.session_end IS NOT NULL
       AND TIMESTAMPDIFF(MINUTE, NEW.session_start, NEW.session_end) > 720 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'A workout session cannot last longer than 12 hours.';
    END IF;

    IF EXISTS (SELECT 1 FROM Sessions s
               WHERE s.user_id = NEW.user_id
                 AND s.session_id <> NEW.session_id
                 AND s.session_start < v_end
                 AND COALESCE(s.session_end, '9999-12-31 00:00:00') > NEW.session_start) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'This workout overlaps another session for the same user.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `Users`
--

DROP TABLE IF EXISTS `Users`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `Users` (
  `id` int(255) NOT NULL AUTO_INCREMENT,
  `first_name` varchar(255) NOT NULL,
  `last_name` varchar(255) NOT NULL,
  `dob` date NOT NULL,
  `phone` varchar(25) NOT NULL,
  `email` varchar(100) NOT NULL,
  `start_date` date NOT NULL DEFAULT current_timestamp(),
  `address` varchar(255) NOT NULL,
  `height_inches` decimal(5,2) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `phone` (`phone`),
  UNIQUE KEY `email` (`email`),
  CONSTRAINT `chk_users_height` CHECK (`height_inches` > 0 and `height_inches` < 120),
  CONSTRAINT `chk_users_email` CHECK (`email` regexp '^[^@ ]+@[^@ ]+[.][^@ ]+$'),
  CONSTRAINT `chk_users_name` CHECK (char_length(trim(`first_name`)) > 0 and char_length(trim(`last_name`)) > 0),
  CONSTRAINT `chk_users_dob_floor` CHECK (`dob` >= '1900-01-01')
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `Users`
--

LOCK TABLES `Users` WRITE;
/*!40000 ALTER TABLE `Users` DISABLE KEYS */;
INSERT INTO `Users` VALUES (1,'James','Carter','1998-04-15','222-222-0001','james.carter@email.com','2026-01-10','123 Main St, Norman, OK',70.00),(2,'Emily','Johnson','2001-08-22','222-222-0002','emily.johnson@email.com','2026-01-15','456 Elm St, Norman, OK',65.00),(3,'Michael','Williams','1995-11-03','222-222-0003','michael.williams@email.com','2026-02-01','789 Oak Ave, Norman, OK',72.00),(4,'Sarah','Anderson','2000-02-18','222-222-0004','sarah.anderson@email.com','2026-02-05','321 Maple Dr, Norman, OK',66.00),(5,'David','Thompson','1997-06-30','222-222-0005','david.thompson@email.com','2026-02-12','654 Cedar Ln, Norman, OK',71.00),(6,'Olivia','Martinez','2002-09-14','222-222-0006','olivia.martinez@email.com','2026-02-20','987 Pine St, Norman, OK',72.00),(7,'Daniel','Brown','1999-12-07','222-222-0007','daniel.brown@email.com','2026-03-01','246 Willow Rd, Norman, OK',69.00),(8,'Sophia','Davis','1996-05-25','222-222-0008','sophia.davis@email.com','2026-03-10','135 Birch Ave, Norman, OK',67.00),(9,'Braxton','Williams','2007-01-13','111-111-0009','braxton.williams@ou.edu','2026-11-10','10 Cloverfield Lane',69.00),(10,'John','Locke','1956-05-30','481-516-2342','johnlocke@email.com','2026-12-01','The Island',70.00),(19,'Jackson','Smith','1996-07-17','333-333-3333','email@email.com','2026-12-03','Address 01',72.00);
/*!40000 ALTER TABLE `Users` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `prevent_future_users_insert`
BEFORE INSERT ON `Users`
FOR EACH ROW
BEGIN
    IF NEW.dob > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Date of birth cannot be in the future.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `format_users_phone_insert`
BEFORE INSERT ON `Users`
FOR EACH ROW
BEGIN
    DECLARE digits VARCHAR(25);

    SET digits = REGEXP_REPLACE(NEW.phone, '[^0-9]', '');

    IF CHAR_LENGTH(digits) <> 10 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Phone number must contain exactly 10 digits.';
    END IF;

    SET NEW.phone = CONCAT(
        SUBSTRING(digits, 1, 3), '-',
        SUBSTRING(digits, 4, 3), '-',
        SUBSTRING(digits, 7, 4)
    );
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `prevent_future_users_update`
BEFORE UPDATE ON `Users`
FOR EACH ROW
BEGIN
    IF NEW.dob > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Date of birth cannot be in the future.';
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_unicode_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `format_users_phone_update`
BEFORE UPDATE ON `Users`
FOR EACH ROW
BEGIN
    DECLARE digits VARCHAR(25);

    SET digits = REGEXP_REPLACE(NEW.phone, '[^0-9]', '');

    IF CHAR_LENGTH(digits) <> 10 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Phone number must contain exactly 10 digits.';
    END IF;

    SET NEW.phone = CONCAT(
        SUBSTRING(digits, 1, 3), '-',
        SUBSTRING(digits, 4, 3), '-',
        SUBSTRING(digits, 7, 4)
    );
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Temporary table structure for view `exercise_library`
--

DROP TABLE IF EXISTS `exercise_library`;
/*!50001 DROP VIEW IF EXISTS `exercise_library`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `exercise_library` AS SELECT
 1 AS `exercise_id`,
  1 AS `exercise_name`,
  1 AS `equipment_type`,
  1 AS `movement_type`,
  1 AS `description`,
  1 AS `primary_muscles`,
  1 AS `secondary_muscles`,
  1 AS `stabilizer_muscles` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `personal_records`
--

DROP TABLE IF EXISTS `personal_records`;
/*!50001 DROP VIEW IF EXISTS `personal_records`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `personal_records` AS SELECT
 1 AS `user_id`,
  1 AS `exercise_id`,
  1 AS `exercise_name`,
  1 AS `max_weight`,
  1 AS `max_reps`,
  1 AS `best_est_1rm`,
  1 AS `total_sets` */;
SET character_set_client = @saved_cs_client;

--
-- Temporary table structure for view `session_summary`
--

DROP TABLE IF EXISTS `session_summary`;
/*!50001 DROP VIEW IF EXISTS `session_summary`*/;
SET @saved_cs_client     = @@character_set_client;
SET character_set_client = utf8;
/*!50001 CREATE VIEW `session_summary` AS SELECT
 1 AS `session_id`,
  1 AS `user_id`,
  1 AS `user_name`,
  1 AS `session_start`,
  1 AS `session_end`,
  1 AS `session_status`,
  1 AS `duration_minutes`,
  1 AS `total_sets`,
  1 AS `exercises_done`,
  1 AS `total_volume` */;
SET character_set_client = @saved_cs_client;

--
-- Dumping events for database 'Workout_Database'
--

--
-- Dumping routines for database 'Workout_Database'
--
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `age` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `age`(dob DATE) RETURNS int(11)
    NO SQL
    DETERMINISTIC
BEGIN
    IF dob IS NULL THEN
        RETURN NULL;
    END IF;
    RETURN TIMESTAMPDIFF(YEAR, dob, CURDATE());
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `bmi` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `bmi`(weight_lb DECIMAL(6,2), height_in DECIMAL(5,2)) RETURNS decimal(5,1)
    NO SQL
    DETERMINISTIC
BEGIN
    IF weight_lb IS NULL OR height_in IS NULL OR weight_lb <= 0 OR height_in <= 0 THEN
        RETURN NULL;
    END IF;
    RETURN ROUND(703 * weight_lb / (height_in * height_in), 1);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `bmi_category` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `bmi_category`(the_bmi DECIMAL(5,1)) RETURNS varchar(15) CHARSET utf8mb4 COLLATE utf8mb4_general_ci
    NO SQL
    DETERMINISTIC
BEGIN
    IF the_bmi IS NULL THEN RETURN NULL; END IF;
    IF the_bmi < 18.5 THEN RETURN 'Underweight'; END IF;
    IF the_bmi < 25 THEN RETURN 'Normal'; END IF;
    IF the_bmi < 30 THEN RETURN 'Overweight'; END IF;
    RETURN 'Obese';
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `estimated_1rm` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `estimated_1rm`(weight_lb DECIMAL(6,2), reps INT) RETURNS decimal(8,2)
    NO SQL
    DETERMINISTIC
BEGIN
    IF weight_lb IS NULL OR reps IS NULL OR weight_lb < 0 OR reps < 1 THEN
        RETURN NULL;
    END IF;
    IF reps = 1 THEN
        RETURN weight_lb;
    END IF;
    RETURN ROUND(weight_lb * (1 + reps / 30), 2);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP FUNCTION IF EXISTS `latest_bodyweight` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` FUNCTION `latest_bodyweight`(person_id INT) RETURNS decimal(6,2)
    READS SQL DATA
BEGIN
    RETURN (
        SELECT weight_pounds
        FROM Bodyweight_History
        WHERE user_id = person_id
        ORDER BY recorded_at DESC, record_id DESC
        LIMIT 1
    );
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `add_set` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `add_set`(
    IN workout_id INT,
    IN lift_id INT,
    IN pounds DECIMAL(6,2),
    IN how_many INT,
    OUT new_number INT
)
BEGIN
    DECLARE started DATETIME;
    SET started = (
        SELECT session_start FROM Sessions
        WHERE session_id = workout_id AND session_end IS NULL AND session_status = 'Active'
    );
    IF started IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That workout is not open.';
    END IF;
    IF started < NOW() - INTERVAL 12 HOUR THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This workout has been open too long. End it and start a new one.';
    END IF;

    SELECT IFNULL(MAX(set_number), 0) + 1 INTO new_number
    FROM Session_Sets
    WHERE session_id = workout_id AND exercise_id = lift_id;

    INSERT INTO Session_Sets (session_id, exercise_id, set_number, weight, reps)
    VALUES (workout_id, lift_id, new_number, pounds, how_many);
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_bodyweight` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_bodyweight`(IN which_record INT, IN person_id INT)
BEGIN
    IF which_record IS NULL OR person_id IS NULL
       OR NOT EXISTS (
           SELECT 1 FROM Bodyweight_History
           WHERE record_id = which_record AND user_id = person_id
       ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That weigh-in is not in the log.';
    END IF;
    DELETE FROM Bodyweight_History
    WHERE record_id = which_record AND user_id = person_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `delete_set` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `delete_set`(IN which_set INT)
BEGIN
    IF which_set IS NULL OR NOT EXISTS (SELECT 1 FROM Session_Sets WHERE set_id = which_set) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That set is not in the log.';
    END IF;
    DELETE FROM Session_Sets WHERE set_id = which_set;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `end_session` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `end_session`(IN workout_id INT)
BEGIN
    DECLARE started DATETIME;
    SET started = (
        SELECT session_start FROM Sessions
        WHERE session_id = workout_id AND session_end IS NULL AND session_status = 'Active'
    );
    IF started IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That workout is not open.';
    END IF;

    UPDATE Sessions
    SET session_end = LEAST(NOW(), started + INTERVAL 12 HOUR),
        session_status = 'Completed'
    WHERE session_id = workout_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `exercise_progress` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `exercise_progress`(IN person_id INT, IN lift_id INT)
BEGIN
    IF person_id IS NULL OR lift_id IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Choose a person and an exercise.';
    END IF;

    SELECT s.session_id,
           s.session_start AS session_date,
           MAX(ss.weight) AS best_weight,
           MAX(estimated_1rm(ss.weight, ss.reps)) AS best_est_1rm,
           SUM(ss.weight * ss.reps) AS total_volume,
           COUNT(*) AS total_sets
    FROM Sessions s
    JOIN Session_Sets ss ON ss.session_id = s.session_id
    WHERE s.user_id = person_id AND ss.exercise_id = lift_id
    GROUP BY s.session_id, s.session_start
    ORDER BY s.session_start;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `log_bodyweight` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `log_bodyweight`(
    IN person_id INT,
    IN pounds DECIMAL(6,2),
    IN weighed_at DATETIME,
    OUT new_id INT
)
BEGIN
    DECLARE when_at DATETIME;
    IF person_id IS NULL OR NOT EXISTS (SELECT 1 FROM Users WHERE id = person_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That person is not in the log.';
    END IF;
    IF pounds IS NULL OR pounds <= 0 OR pounds > 1500 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Weight must be between 1 and 1500 lb.';
    END IF;

    SET when_at = IFNULL(weighed_at, NOW());
    IF when_at > NOW() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A weigh-in cannot be in the future.';
    END IF;

    INSERT INTO Bodyweight_History (user_id, weight_pounds, recorded_at)
    VALUES (person_id, pounds, when_at);
    SET new_id = LAST_INSERT_ID();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `muscle_volume` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `muscle_volume`(IN person_id INT, IN how_many_days INT)
BEGIN
    IF person_id IS NULL OR person_id < 1 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Choose a person.';
    END IF;

    SELECT COALESCE(m.common_name, m.muscle_name) AS muscle,
           m.body_region,
           COUNT(ss.set_id) AS total_sets,
           SUM(CASE WHEN em.muscle_role = 'Primary' THEN 1 ELSE 0 END) AS primary_sets,
           ROUND(SUM(CASE WHEN em.muscle_role = 'Primary' THEN ss.weight * ss.reps ELSE 0 END), 0) AS primary_volume
    FROM Sessions s
    JOIN Session_Sets ss ON ss.session_id = s.session_id
    JOIN Exercise_Muscles em ON em.exercise_id = ss.exercise_id
    JOIN Muscles m ON m.muscle_id = em.muscle_id
    WHERE s.user_id = person_id
      AND (how_many_days IS NULL OR s.session_start >= NOW() - INTERVAL how_many_days DAY)
    GROUP BY m.muscle_id, m.common_name, m.muscle_name, m.body_region
    ORDER BY primary_volume DESC, total_sets DESC;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `start_session` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `start_session`(IN person_id INT, OUT new_id INT)
BEGIN
    IF person_id IS NULL OR NOT EXISTS (SELECT 1 FROM Users WHERE id = person_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That person is not in the log.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM Sessions
        WHERE user_id = person_id AND session_end IS NULL AND session_status = 'Active'
    ) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'This person already has a workout open.';
    END IF;

    INSERT INTO Sessions (user_id, session_start, session_status)
    VALUES (person_id, NOW(), 'Active');
    SET new_id = LAST_INSERT_ID();
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `update_set` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `update_set`(IN which_set INT, IN pounds DECIMAL(6,2), IN how_many INT)
BEGIN
    IF which_set IS NULL OR NOT EXISTS (SELECT 1 FROM Session_Sets WHERE set_id = which_set) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That set is not in the log.';
    END IF;
    UPDATE Session_Sets
    SET weight = pounds, reps = how_many
    WHERE set_id = which_set;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'STRICT_TRANS_TABLES,ERROR_FOR_DIVISION_BY_ZERO,NO_AUTO_CREATE_USER,NO_ENGINE_SUBSTITUTION' */ ;
/*!50003 DROP PROCEDURE IF EXISTS `user_summary` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`localhost` PROCEDURE `user_summary`(IN person_id INT)
BEGIN
    IF person_id IS NULL OR NOT EXISTS (SELECT 1 FROM Users WHERE id = person_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'That person is not in the log.';
    END IF;

    SELECT u.id,
           CONCAT(u.first_name, ' ', u.last_name) AS full_name,
           age(u.dob) AS age,
           u.height_inches,
           (SELECT b.weight_pounds FROM Bodyweight_History b
             WHERE b.user_id = u.id
             ORDER BY b.recorded_at, b.record_id
             LIMIT 1) AS starting_weight,
           latest_bodyweight(u.id) AS latest_weight,
           (SELECT COUNT(*) FROM Bodyweight_History b WHERE b.user_id = u.id) AS weigh_ins,
           bmi(latest_bodyweight(u.id), u.height_inches) AS bmi,
           bmi_category(bmi(latest_bodyweight(u.id), u.height_inches)) AS bmi_category,
           (SELECT COUNT(*) FROM Sessions s
             WHERE s.user_id = u.id AND s.session_status = 'Completed') AS completed_sessions,
           (SELECT IFNULL(SUM(TIMESTAMPDIFF(MINUTE, s.session_start, s.session_end)), 0)
              FROM Sessions s
             WHERE s.user_id = u.id AND s.session_status = 'Completed') AS total_minutes,
           (SELECT IFNULL(SUM(ss.weight * ss.reps), 0)
              FROM Session_Sets ss
              JOIN Sessions s ON s.session_id = ss.session_id
             WHERE s.user_id = u.id) AS total_volume,
           (SELECT MAX(s.session_start) FROM Sessions s WHERE s.user_id = u.id) AS last_workout
    FROM Users u
    WHERE u.id = person_id;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Current Database: `Workout_Database`
--

USE `Workout_Database`;

--
-- Final view structure for view `exercise_library`
--

/*!50001 DROP VIEW IF EXISTS `exercise_library`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `workout_database`.`exercise_library` AS select `e`.`exercise_id` AS `exercise_id`,`e`.`exercise_name` AS `exercise_name`,`e`.`equipment_type` AS `equipment_type`,`e`.`movement_type` AS `movement_type`,`e`.`description` AS `description`,group_concat(case when `em`.`muscle_role` = 'Primary' then coalesce(`m`.`common_name`,`m`.`muscle_name`) end order by coalesce(`m`.`common_name`,`m`.`muscle_name`) ASC separator ', ') AS `primary_muscles`,group_concat(case when `em`.`muscle_role` = 'Secondary' then coalesce(`m`.`common_name`,`m`.`muscle_name`) end order by coalesce(`m`.`common_name`,`m`.`muscle_name`) ASC separator ', ') AS `secondary_muscles`,group_concat(case when `em`.`muscle_role` = 'Stabilizer' then coalesce(`m`.`common_name`,`m`.`muscle_name`) end order by coalesce(`m`.`common_name`,`m`.`muscle_name`) ASC separator ', ') AS `stabilizer_muscles` from ((`workout_database`.`exercises` `e` left join `workout_database`.`exercise_muscles` `em` on(`em`.`exercise_id` = `e`.`exercise_id`)) left join `workout_database`.`muscles` `m` on(`m`.`muscle_id` = `em`.`muscle_id`)) group by `e`.`exercise_id`,`e`.`exercise_name`,`e`.`equipment_type`,`e`.`movement_type`,`e`.`description` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `personal_records`
--

/*!50001 DROP VIEW IF EXISTS `personal_records`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `workout_database`.`personal_records` AS select `s`.`user_id` AS `user_id`,`ss`.`exercise_id` AS `exercise_id`,`e`.`exercise_name` AS `exercise_name`,max(`ss`.`weight`) AS `max_weight`,max(`ss`.`reps`) AS `max_reps`,max(`estimated_1rm`(`ss`.`weight`,`ss`.`reps`)) AS `best_est_1rm`,count(0) AS `total_sets` from ((`workout_database`.`session_sets` `ss` join `workout_database`.`sessions` `s` on(`s`.`session_id` = `ss`.`session_id`)) join `workout_database`.`exercises` `e` on(`e`.`exercise_id` = `ss`.`exercise_id`)) group by `s`.`user_id`,`ss`.`exercise_id`,`e`.`exercise_name` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;

--
-- Final view structure for view `session_summary`
--

/*!50001 DROP VIEW IF EXISTS `session_summary`*/;
/*!50001 SET @saved_cs_client          = @@character_set_client */;
/*!50001 SET @saved_cs_results         = @@character_set_results */;
/*!50001 SET @saved_col_connection     = @@collation_connection */;
/*!50001 SET character_set_client      = utf8mb4 */;
/*!50001 SET character_set_results     = utf8mb4 */;
/*!50001 SET collation_connection      = utf8mb4_general_ci */;
/*!50001 CREATE ALGORITHM=UNDEFINED */
/*!50013 DEFINER=`root`@`localhost` SQL SECURITY DEFINER */
/*!50001 VIEW `workout_database`.`session_summary` AS select `s`.`session_id` AS `session_id`,`s`.`user_id` AS `user_id`,concat(`u`.`first_name`,' ',`u`.`last_name`) AS `user_name`,`s`.`session_start` AS `session_start`,`s`.`session_end` AS `session_end`,`s`.`session_status` AS `session_status`,timestampdiff(MINUTE,`s`.`session_start`,coalesce(`s`.`session_end`,current_timestamp())) AS `duration_minutes`,count(`ss`.`set_id`) AS `total_sets`,count(distinct `ss`.`exercise_id`) AS `exercises_done`,coalesce(sum(`ss`.`weight` * `ss`.`reps`),0) AS `total_volume` from ((`workout_database`.`sessions` `s` join `workout_database`.`users` `u` on(`u`.`id` = `s`.`user_id`)) left join `workout_database`.`session_sets` `ss` on(`ss`.`session_id` = `s`.`session_id`)) group by `s`.`session_id`,`s`.`user_id`,`u`.`first_name`,`u`.`last_name`,`s`.`session_start`,`s`.`session_end`,`s`.`session_status` */;
/*!50001 SET character_set_client      = @saved_cs_client */;
/*!50001 SET character_set_results     = @saved_cs_results */;
/*!50001 SET collation_connection      = @saved_col_connection */;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-03 15:37:48
