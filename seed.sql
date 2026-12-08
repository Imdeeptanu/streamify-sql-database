INSERT INTO "plans" VALUES (1,'Free',0,1,'SD'),(2,'Basic',149,1,'HD'),(3,'Standard',299,2,'FHD'),(4,'Premium',499,4,'4K');
INSERT INTO "genres" VALUES (1,'Drama'),(2,'Action'),(3,'Comedy'),(4,'Thriller'),(5,'Romance');
INSERT INTO "content" VALUES (1,'12th Fail','Movie','True story of an IPS officer who beat the UPSC against all odds.',2023,'U/A 13+','Hindi',147,CURRENT_TIMESTAMP),(2,'Mirzapur','Series','A gritty crime drama set in the heartland of UP.',2018,'A','Hindi',NULL,CURRENT_TIMESTAMP),(3,'Dil Chahta Hai','Movie','Three best friends navigate love and life after college.',2001,'U/A 13+','Hindi',183,CURRENT_TIMESTAMP);
INSERT INTO "content_genres" VALUES (1,1),(1,4),(2,2),(2,4),(3,3),(3,5);
INSERT INTO "episodes" VALUES (1,2,1,1,'Nawab',52),(2,2,1,2,'Waqt',48),(3,2,1,3,'Aadab',55);
INSERT INTO "users" VALUES (1,'deeptanu','deeptanu@email.com','hashed_pw','2000-01-15','India',CURRENT_TIMESTAMP);
INSERT INTO "subscriptions" VALUES (1,1,4,CURRENT_DATE,DATE(CURRENT_DATE,'+30 days'),1);
INSERT INTO "watch_history" VALUES (1,1,3,NULL,CURRENT_TIMESTAMP,100),(2,1,2,1,CURRENT_TIMESTAMP,65);
INSERT INTO "ratings" VALUES (1,1,5,'One of the most inspiring films ever made.',CURRENT_TIMESTAMP);
