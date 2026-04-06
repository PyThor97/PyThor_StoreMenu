CREATE TABLE store_rates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    store_name VARCHAR(255) NOT NULL, 
    rating_1 INT DEFAULT 0,           
    rating_2 INT DEFAULT 0,           
    rating_3 INT DEFAULT 0,           
    rating_4 INT DEFAULT 0,           
    rating_5 INT DEFAULT 0,           
    average_rating FLOAT DEFAULT 0    
);

CREATE TABLE store_reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    store_id INT,                      
    review_text TEXT,                  
    review_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (store_id) REFERENCES store_rates(id) ON DELETE CASCADE
);
