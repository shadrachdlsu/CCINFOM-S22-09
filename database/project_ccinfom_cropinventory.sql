-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: project_ccinfom
-- ------------------------------------------------------
-- Server version	9.4.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `cropinventory`
--

DROP TABLE IF EXISTS `cropinventory`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cropinventory` (
  `inventoryID` int NOT NULL AUTO_INCREMENT,
  `cropID` int NOT NULL,
  `stockQuantity` int NOT NULL,
  `storageID` int NOT NULL,
  `farmerID` int NOT NULL,
  `price` int NOT NULL,
  `cropGrade` int NOT NULL,
  `depositedDate` date NOT NULL,
  PRIMARY KEY (`inventoryID`),
  KEY `cropID` (`cropID`),
  KEY `storageID` (`storageID`),
  KEY `farmerID` (`farmerID`),
  KEY `cropGrade` (`cropGrade`),
  CONSTRAINT `cropinventory_ibfk_1` FOREIGN KEY (`cropID`) REFERENCES `crops` (`cropID`),
  CONSTRAINT `cropinventory_ibfk_2` FOREIGN KEY (`storageID`) REFERENCES `storage` (`storageID`),
  CONSTRAINT `cropinventory_ibfk_3` FOREIGN KEY (`farmerID`) REFERENCES `farmers` (`farmerID`),
  CONSTRAINT `cropinventory_ibfk_4` FOREIGN KEY (`cropGrade`) REFERENCES `cropgrades` (`gradeID`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cropinventory`
--

LOCK TABLES `cropinventory` WRITE;
/*!40000 ALTER TABLE `cropinventory` DISABLE KEYS */;
INSERT INTO `cropinventory` VALUES (1,1,500,1,1,40,1,'2025-01-01'),(2,2,300,1,2,45,1,'2025-01-02'),(3,3,800,3,3,30,2,'2025-01-03'),(4,4,600,3,4,25,2,'2025-01-04'),(5,5,700,4,5,50,1,'2025-01-05'),(6,6,400,4,6,35,1,'2025-01-06'),(7,7,2000,5,7,20,3,'2025-01-07'),(8,8,1500,6,8,18,3,'2025-01-08'),(9,9,900,7,9,60,1,'2025-01-09'),(10,10,971,8,10,55,2,'2025-01-10'),(11,10,10,2,9,521,3,'2025-11-19');
/*!40000 ALTER TABLE `cropinventory` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-11-19 11:16:54
