-- AHAM sample data. Demo stock is local sample inventory, not live supplier inventory.

INSERT OR IGNORE INTO brands(brand_id,name,website_url) VALUES
(1,'Nike','https://www.nike.com/'),(2,'Adidas','https://www.adidas.com/'),(3,'Puma','https://www.puma.com/');

INSERT OR IGNORE INTO categories(category_id,name_en,name_ar) VALUES
(1,'T-Shirts','تيشيرتات'),(2,'Shoes','أحذية'),(3,'Shorts & Pants','شورتات وبناطيل'),(4,'Accessories','إكسسوارات'),(5,'Gloves','قفازات');

INSERT OR IGNORE INTO subcategories(subcategory_id,category_id,name_en,name_ar) VALUES
(1,1,'Lifestyle T-Shirts','تيشيرتات يومية'),(2,1,'Football Team Jerseys','قمصان أندية كرة القدم'),(3,2,'Running Shoes','أحذية جري'),(4,2,'Football Shoes','أحذية كرة قدم'),(5,3,'Sports Shorts','شورتات رياضية'),(6,3,'Sports Pants','بناطيل رياضية'),(7,4,'Sports Bags','حقائب رياضية'),(8,4,'Socks','جوارب'),(9,4,'Footballs','كرات قدم'),(10,5,'Boxing Gloves','قفازات ملاكمة'),(11,5,'Goalkeeper Gloves','قفازات حراس مرمى');

INSERT OR IGNORE INTO suppliers(supplier_id,supplier_name,contact_name,email,phone,address) VALUES
(1,'Nike Distributor Egypt','Sales Desk','sales@nike-distributor.example','+20 100 000 0001','Alexandria, Egypt'),(2,'adidas Egypt','Wholesale Desk','wholesale@adidas-eg.example','+20 100 000 0002','Cairo, Egypt'),(3,'PUMA Egypt','Teamwear Desk','teamwear@puma-eg.example','+20 100 000 0003','Cairo, Egypt'),(4,'Sports Distributor Egypt','Operations','orders@sports-distributor.example','+20 100 000 0004','Alexandria, Egypt'),(5,'Zamalek Store','Store Desk','store@zamaleksc.example','+20 100 000 0005','Giza, Egypt');

INSERT OR IGNORE INTO users(user_id,full_name,email,phone,password_hash,role,address,city,preferred_language) VALUES
(1,'Store Administrator','admin@sportsstore.local','01000000001','pbkdf2_sha256$260000$sports-store-admin-salt$2501782058ac5b6b8f283d0c5bc576b57362f89dbdc44db2abef0b7b96414b73','admin','AHAM Office','Alexandria','en'),
(2,'Demo Customer','customer@sportsstore.local','01000000002','pbkdf2_sha256$260000$sports-store-customer-salt$f2be5b0878b68eb54a55aa9190b3f51d21d65855125a7d5c78dc8aab7d29d18a','customer','Smouha','Alexandria','en');

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (1,'JER-REAL-2526','Real Madrid 25/26 Home Jersey','قميص ريال مدريد الأساسي 2025/26','Supporter-focused adidas home jersey. The 25/26 design uses white as its base with subtle detailing.','قميص جماهيري لريال مدريد من أديداس، بتصميم الموسم 2025/26 باللون الأبيض وتفاصيل دقيقة.',2,1,2,'Real Madrid',734930,'verified',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (1,1,'https://www.univers-du-foot.com/media/catalog/product/cache/1/image/9df78eab33525d08d6e5fb8d27136e95/2005665000004_1.jpg','Real Madrid 25/26 Home Jersey','https://www.adidas.com.eg/en/real-madrid-25-26-home-jersey/JJ1931.html',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (2,'JER-BAR-2526','FC Barcelona 25/26 Home Jersey','قميص برشلونة الأساسي 2025/26','Nike 2025/26 Stadium Home replica shirt in the club’s blue and garnet colours.','قميص نايكي الأساسي لبرشلونة لموسم 2025/26 بألوان النادي الأزرق والأحمر الداكن.',1,1,2,'FC Barcelona',499000,'demonstration',1,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (2,2,'https://www.sportline.com.sv/media/catalog/product/h/j/hj4590-456_phsfh001-2000.jpeg?bg-color=255%2C255%2C255&canvas=%3A&fit=bounds&height=&optimize=medium&width=','FC Barcelona 25/26 Home Jersey','https://www.nike.com/gb/t/fc-barcelona-2025-26-stadium-thuis-dri-fit-replicavoetbalshirt-heren-zH8xTH/HJ4590-456',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (3,'JER-MUN-2526','Manchester United 25/26 Home Jersey','قميص مانشستر يونايتد الأساسي 2025/26','adidas 2025/26 home football shirt in the club’s traditional red colourway.','قميص أديداس الأساسي لمانشستر يونايتد لموسم 2025/26 باللون الأحمر التقليدي.',2,1,2,'Manchester United',664930,'verified',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (3,3,'https://www.soccervillage.com/mm5/graphics/00000001/1/ji7428_g01_960x960.jpg','Manchester United 25/26 Home Jersey','https://www.adidas.com.eg/en/men-kits-football-jerseys',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (4,'JER-LIV-2526','Liverpool FC 25/26 Home Jersey','قميص ليفربول الأساسي 2025/26','adidas 2025/26 home shirt in Liverpool red with white detailing.','قميص أديداس الأساسي لليفربول لموسم 2025/26 باللون الأحمر مع تفاصيل بيضاء.',2,1,2,'Liverpool FC',629940,'verified',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (4,4,'https://cdn.media.amplience.net/i/frasersdev/37723108_o.jpg?v=20251008173024','Liverpool FC 25/26 Home Jersey','https://www.adidas.com.eg/en/kits-men-w',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (5,'JER-MCI-2526','Manchester City 25/26 Home Jersey','قميص مانشستر سيتي الأساسي 2025/26','PUMA 2025/26 Manchester City home jersey in sky blue.','قميص بوما الأساسي لمانشستر سيتي لموسم 2025/26 باللون السماوي.',3,1,2,'Manchester City',520000,'demonstration',3,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (5,5,'https://shop.mancity.com/dw/image/v2/BDWJ_PRD/on/demandware.static/-/Sites-master-catalog-MAN/default/dwd3cc3a78/images/large/701237128001_pp_01_mcfc.png?sh=1600&sm=fit&sw=1600','Manchester City 25/26 Home Jersey','https://shop.mancity.com/au/en/manchester-city-home-jersey-2025-26/701237128-teamlightblue.html',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (6,'JER-BAY-2526','Bayern Munich 25/26 Home Jersey','قميص بايرن ميونخ الأساسي 2025/26','adidas 2025/26 Bayern Munich home stadium jersey in red and white.','قميص أديداس الأساسي لبايرن ميونخ لموسم 2025/26 بالأحمر والأبيض.',2,1,2,'Bayern Munich',682435,'verified',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (6,6,'https://www.unisportsoccer.com/cdn/shop/files/3sWRxlnd_RED.png?v=1767970184&width=1500','Bayern Munich 25/26 Home Jersey','https://www.adidas.com.eg/en/kits-men-w',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (7,'JER-PSG-2526','Paris Saint-Germain 25/26 Home Jersey','قميص باريس سان جيرمان الأساسي 2025/26','Nike 2025/26 PSG home jersey in midnight navy with a red and white central design.','قميص نايكي الأساسي لباريس سان جيرمان لموسم 2025/26 باللون الكحلي مع تفاصيل حمراء وبيضاء.',1,1,2,'Paris Saint-Germain',469000,'demonstration',1,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (7,7,'https://stefanssoccer.com/cdn/shop/files/AURORA_HJ4593-411_PHSFH001-2000_clipped_rev_1.png?v=1759957073','Paris Saint-Germain 25/26 Home Jersey','https://stefanssoccer.com/products/nike-hj4593-411-nike-paris-saint-germain-25-26-home-jersey-midnight-navy-midnight-navy-white-launch-5-1-25',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (8,'JER-JUV-2526','Juventus 25/26 Home Jersey','قميص يوفنتوس الأساسي 2025/26','adidas Juventus 2025/26 home jersey with black and white striping.','قميص أديداس الأساسي ليوفنتوس لموسم 2025/26 بخطوط سوداء وبيضاء.',2,1,2,'Juventus',734930,'verified',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (8,8,'https://focivilag.hu/storage/89881/JJ4314_1_APPAREL_Photography_Front-Center-View_transparent.png','Juventus 25/26 Home Jersey','https://focivilag.hu/hu/products/juventus-fc-202526-authentic-hazai-mez-feher-fekete',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (9,'JER-MIL-2526','AC Milan 25/26 Home Jersey','قميص إيه سي ميلان الأساسي 2025/26','PUMA 2025/26 AC Milan home shirt with the traditional red and black stripes.','قميص بوما الأساسي لإيه سي ميلان لموسم 2025/26 بالخطوط الحمراء والسوداء التقليدية.',3,1,2,'AC Milan',449000,'demonstration',3,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (9,9,'https://cdn.media.amplience.net/i/frasersdev/37702308_o?%24h-ttl%24=&fmt=auto&h=767&sm=scaleFit&upscale=false&w=767','AC Milan 25/26 Home Jersey','https://www.sportsdirect.com.my/puma-ac-milan-25/26-home-shirts-adults-377023',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (10,'JER-CHE-2526','Chelsea FC 25/26 Home Jersey','قميص تشيلسي الأساسي 2025/26','Nike 2025/26 Chelsea home shirt in royal blue.','قميص نايكي الأساسي لتشيلسي لموسم 2025/26 باللون الأزرق الملكي.',1,1,2,'Chelsea FC',479000,'demonstration',1,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (10,10,'https://cdn.media.amplience.net/i/frasersdev/37732318_o.jpg?v=20250919110143','Chelsea FC 25/26 Home Jersey','https://www.sportsdirect.com.my/nike-chelsea-home-shirt-2025-2026-adults-377323',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (11,'JER-AHL-2526','Al Ahly SC Home Jersey 25/26','قميص الأهلي الأساسي 2025/26','A red Al Ahly SC home football shirt shown in the 2025/26 listing. Season and official licensing should be confirmed with the seller before retail use.','قميص الأهلي الأحمر الأساسي كما يظهر في عرض موسم 2025/26. يُرجى تأكيد الموسم والترخيص الرسمي مع البائع قبل البيع التجاري.',2,1,2,'Al Ahly SC',185000,'demonstration',4,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (11,11,'https://www.uaejersey.com/cdn/shop/files/Screenshot_2025-07-01_191101.png?v=1751382979','Al Ahly SC Home Jersey 25/26','https://www.uaejersey.com/products/al-ahly-sc-home-jersey-2024-2025-copy-3',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (12,'JER-ZAM-HOME','Zamalek SC Home Jersey','قميص الزمالك الأساسي','White Zamalek SC home shirt with the club’s red horizontal brushstroke design. Season is not stated in the cited product listing.','قميص الزمالك الأبيض بخطوط حمراء أفقية. الموسم غير محدد في صفحة المنتج المشار إليها.',1,1,2,'Zamalek SC',179000,'demonstration',5,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (12,12,'https://store.zamaleksc.com/storage/media/rPKyt732jMn5pChIkDOra4qAyiwmHFgzqg0UHgYU.jpg','Zamalek SC Home Jersey','https://store.zamaleksc.com/products/juan-bezerra-home-jersey-from-nike',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (13,'TS-NIKE-CLUB','Nike Sportswear Club Men’s T-Shirt','تيشيرت نايكي سبورتسوير كلوب','Everyday cotton sportswear T-shirt with a small Nike chest logo.','تيشيرت قطني للاستخدام اليومي بشعار نايكي صغير على الصدر.',1,1,1,NULL,119900,'demonstration',1,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (13,13,'https://www.nike.ae/dw/image/v2/BDVB_PRD/on/demandware.static/-/Sites-akeneo-master-catalog/default/dw14a39c30/nk/736/3/b/8/9/3/7363b893_0465_488d_be04_a4fa446dffe5.jpg?q=100&sh=700&sm=fit&strip=false&sw=700','Nike Sportswear Club Men’s T-Shirt','https://www.nike.ae/en/sportswear-club-mens-t-shirt/NKFD1184-476.html',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (14,'SH-NIKE-PEG41','Nike Pegasus 41 Running Shoes','حذاء نايكي بيجاسوس 41 للجري','Road-running shoe with ReactX foam, dual Air Zoom units and a breathable engineered mesh upper.','حذاء للجري على الطرق بنعل ReactX ووحدتي Air Zoom وطبقة علوية شبكية جيدة التهوية.',1,2,3,NULL,650000,'demonstration',1,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (14,14,'https://irunsg.com/cdn/shop/files/main-1110x740.psd-2024-10-18T152520.985_1024x1024.png?v=1729236350','Nike Pegasus 41 Running Shoes','https://www.nike.ae/en/pegasus-41-mens-road-running-shoes/NKFD2722-101.html',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (15,'SH-ADI-UB5','adidas Ultraboost 5 Running Shoes','حذاء أديداس ألترا بوست 5 للجري','Running shoe with a Light BOOST midsole and a flexible knit upper.','حذاء جري بنعل Light BOOST وطبقة علوية مرنة من النسيج.',2,2,3,NULL,850000,'demonstration',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (15,15,'https://en-qa.sssports.com/dw/image/v2/BDVB_PRD/on/demandware.static/-/Sites-akeneo-master-catalog/default/dwff57c40b/sss/SSS2/A/D/I/D/8/SSS2_ADID8813_4067889477688_1.jpg?sh=700&sm=fit&sw=700','adidas Ultraboost 5 Running Shoes','https://en-qa.sssports.com/adidas-mens-ultraboost-5-running-shoes/4067889477817.html',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (16,'SH-PUMA-FUT8','Puma Future 8 Ultimate FG Football Boots','حذاء بوما فيوتشر 8 ألتيميت لكرة القدم','Firm-ground football boots with FUZIONSKIN construction and GripControl Pro detailing.','حذاء كرة قدم للملاعب الطبيعية بتقنية FUZIONSKIN وتفاصيل GripControl Pro.',3,2,4,NULL,1100000,'demonstration',3,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (16,16,'https://www.prodirectsport.us/cdn/shop/files/1035499_main.jpg?v=1774362079','Puma Future 8 Ultimate FG Football Boots','https://www.prodirectsport.us/products/puma-future-8-ultimate-firm-ground-heat-fire-puma-black-ravish-adult-cleats-1035499',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (17,'SH-ADI-ENT22','adidas Entrada 22 Soccer Shorts','شورت أديداس إنتـرادا 22 لكرة القدم','Lightweight football shorts with an elastic drawcord waist and AEROREADY fabric.','شورت كرة قدم خفيف بخصر مطاطي ورباط ونسيج AEROREADY.',2,3,5,NULL,125000,'demonstration',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (17,17,'https://aggressivesoccer.com/cdn/shop/files/1_db5510e3-633e-4aef-b801-29a25c03c050.jpg?v=1745777765&width=1946','adidas Entrada 22 Soccer Shorts','https://aggressivesoccer.com/products/adidas-entrada-22-shorts',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (18,'PT-PUMA-TGSLIM','Puma teamGOAL Slim Training Trousers','بنطال بوما تيم جوول الرياضي','Slim-fit training trousers with an elastic waistband and tapered legs.','بنطال تدريب بقصة ضيقة وخصر مطاطي وأرجل متدرجة.',3,3,6,NULL,220000,'demonstration',3,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (18,18,'https://thumblr.uniid.it/product/338049/1a517adefadc.jpg','Puma teamGOAL Slim Training Trousers','https://www.unisportstore.com/training-pants/puma-training-trousers-teamgoal-puma-blackpuma-white/338049/',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (19,'AC-PUMA-TGBAG','Puma teamGOAL Football Backpack','حقيبة بوما تيم جوول لكرة القدم','24L team backpack with a main compartment, front zip pocket and side mesh pockets.','حقيبة فريق بسعة 24 لترًا، بحجرة رئيسية وجيب أمامي بسحاب وجيوب شبكية جانبية.',3,4,7,NULL,227400,'verified',3,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (19,19,'https://cdn.plutosport.com/a/ProductMedia/Puma/P.PUMA.BACK.8619/090239-01_g1.jpg?33=&profile=product_base_image','Puma teamGOAL Football Backpack','https://eg.puma.com/en-eg/products/09023901-teamgoal-football-backpack',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (20,'AC-NIKE-SOCKS','Nike Everyday Cushioned Crew Socks (3 Pairs)','جوارب نايكي إيفريداي مبطنة (3 أزواج)','Three-pair crew socks with a cushioned terry sole and supportive arch band.','ثلاثة أزواج من الجوارب برقبة متوسطة ونعل مبطن ودعم لقوس القدم.',1,4,8,NULL,95000,'demonstration',1,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (20,20,'https://www.jeanjail.com.au/cdn/shop/files/NikeEverydayCushionedCrewSock3PairsWhite.jpg?crop=center&height=1200&v=1760670297&width=1200','Nike Everyday Cushioned Crew Socks (3 Pairs)','https://www.jeanjail.com.au/products/everyday-cush-crew-sock-3pk-white',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (21,'AC-ADI-UCLBALL','adidas UCL League 25/26 League Stage Football','كرة أديداس دوري أبطال أوروبا 25/26','League-stage football with the UEFA Champions League star-panel design.','كرة دوري بمرحلة الدوري بتصميم نجوم دوري أبطال أوروبا.',2,4,9,NULL,280000,'demonstration',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (21,21,'https://assets.adidas.com/images/h_2000%2Cf_auto%2Cq_auto%2Cfl_lossy%2Cc_fill%2Cg_auto/19884713b26146c2a4f95f287884ebc6_9366/UCL_League_25-26_League_Stage_Boxed_Ball_White_JP1548_01_00_standard.jpg','adidas UCL League 25/26 League Stage Football','https://www.adidas.co.uk/ucl-league-25-26-league-stage-boxed-ball/JP1548.html',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (22,'GL-ADI-HYB100','adidas Hybrid 100 Boxing Gloves','قفازات أديداس هايبرد 100 للملاكمة','Pair of boxing gloves with padded striking surface and hook-and-loop wrist closure.','زوج قفازات ملاكمة بسطح مبطن وإغلاق معصم باللاصق.',2,5,10,NULL,240000,'demonstration',2,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (22,22,'https://hobbybox.fi/media/catalog/product/a/d/adidas-hybrid-100-nyrkkeilyhanskat_2.jpg?image-type=image&store=hobby_ie','adidas Hybrid 100 Boxing Gloves','https://www.hobbybox.ie/p/adidas-hybrid-100-boxing-gloves',1,0);

INSERT OR IGNORE INTO products(product_id,sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id,is_active) VALUES (23,'GL-PUMA-FUTURE','Puma Future Goalkeeper Gloves','قفازات حارس مرمى بوما فيوتشر','Goalkeeper gloves with a textured palm and flexible backhand construction.','قفازات حارس مرمى بكف ذي ملمس مانح للتماسك وظهر مرن.',3,5,11,NULL,350000,'demonstration',3,1);

INSERT OR IGNORE INTO product_images(image_id,product_id,image_url,alt_text,source_page,is_primary,sort_order) VALUES (23,23,'https://www.elpalaciodehierro.com/on/demandware.static/-/Sites-palacio-master-catalog/default/dwa3fb3d43/images/43208456/large/43208456_x1.jpg','Puma Future Goalkeeper Gloves','https://www.elpalaciodehierro.com/puma-guantes-para-portero-future-hombre-43208456.html',1,0);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (1,1,'S','White','JER-REAL-2526-S-001',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (2,1,'M','White','JER-REAL-2526-M-002',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (3,1,'L','White','JER-REAL-2526-L-003',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (4,1,'XL','White','JER-REAL-2526-XL-004',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (5,2,'S','Blue / Garnet','JER-BAR-2526-S-005',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (6,2,'M','Blue / Garnet','JER-BAR-2526-M-006',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (7,2,'L','Blue / Garnet','JER-BAR-2526-L-007',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (8,2,'XL','Blue / Garnet','JER-BAR-2526-XL-008',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (9,3,'S','Red','JER-MUN-2526-S-009',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (10,3,'M','Red','JER-MUN-2526-M-010',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (11,3,'L','Red','JER-MUN-2526-L-011',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (12,3,'XL','Red','JER-MUN-2526-XL-012',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (13,4,'S','Red','JER-LIV-2526-S-013',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (14,4,'M','Red','JER-LIV-2526-M-014',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (15,4,'L','Red','JER-LIV-2526-L-015',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (16,4,'XL','Red','JER-LIV-2526-XL-016',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (17,5,'S','Sky Blue','JER-MCI-2526-S-017',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (18,5,'M','Sky Blue','JER-MCI-2526-M-018',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (19,5,'L','Sky Blue','JER-MCI-2526-L-019',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (20,5,'XL','Sky Blue','JER-MCI-2526-XL-020',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (21,6,'S','Red / White','JER-BAY-2526-S-021',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (22,6,'M','Red / White','JER-BAY-2526-M-022',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (23,6,'L','Red / White','JER-BAY-2526-L-023',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (24,6,'XL','Red / White','JER-BAY-2526-XL-024',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (25,7,'S','Navy','JER-PSG-2526-S-025',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (26,7,'M','Navy','JER-PSG-2526-M-026',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (27,7,'L','Navy','JER-PSG-2526-L-027',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (28,7,'XL','Navy','JER-PSG-2526-XL-028',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (29,8,'S','Black / White','JER-JUV-2526-S-029',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (30,8,'M','Black / White','JER-JUV-2526-M-030',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (31,8,'L','Black / White','JER-JUV-2526-L-031',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (32,8,'XL','Black / White','JER-JUV-2526-XL-032',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (33,9,'S','Red / Black','JER-MIL-2526-S-033',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (34,9,'M','Red / Black','JER-MIL-2526-M-034',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (35,9,'L','Red / Black','JER-MIL-2526-L-035',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (36,9,'XL','Red / Black','JER-MIL-2526-XL-036',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (37,10,'S','Royal Blue','JER-CHE-2526-S-037',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (38,10,'M','Royal Blue','JER-CHE-2526-M-038',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (39,10,'L','Royal Blue','JER-CHE-2526-L-039',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (40,10,'XL','Royal Blue','JER-CHE-2526-XL-040',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (41,11,'S','Red','JER-AHL-2526-S-041',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (42,11,'M','Red','JER-AHL-2526-M-042',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (43,11,'L','Red','JER-AHL-2526-L-043',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (44,11,'XL','Red','JER-AHL-2526-XL-044',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (45,12,'S','White / Red','JER-ZAM-HOME-S-045',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (46,12,'M','White / Red','JER-ZAM-HOME-M-046',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (47,12,'L','White / Red','JER-ZAM-HOME-L-047',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (48,12,'XL','White / Red','JER-ZAM-HOME-XL-048',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (49,13,'S','Court Blue','TS-NIKE-CLUB-S-049',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (50,13,'M','Court Blue','TS-NIKE-CLUB-M-050',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (51,13,'L','Court Blue','TS-NIKE-CLUB-L-051',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (52,14,'40','White / Red','SH-NIKE-PEG41-40-052',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (53,14,'41','White / Red','SH-NIKE-PEG41-41-053',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (54,14,'42','White / Red','SH-NIKE-PEG41-42-054',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (55,15,'40','White','SH-ADI-UB5-40-055',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (56,15,'41','White','SH-ADI-UB5-41-056',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (57,15,'42','White','SH-ADI-UB5-42-057',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (58,16,'40','Orange','SH-PUMA-FUT8-40-058',1);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (59,16,'41','Orange','SH-PUMA-FUT8-41-059',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (60,16,'42','Orange','SH-PUMA-FUT8-42-060',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (61,17,'S','Black','SH-ADI-ENT22-S-061',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (62,17,'M','Black','SH-ADI-ENT22-M-062',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (63,17,'L','Black','SH-ADI-ENT22-L-063',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (64,18,'S','Black','PT-PUMA-TGSLIM-S-064',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (65,18,'M','Black','PT-PUMA-TGSLIM-M-065',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (66,18,'L','Black','PT-PUMA-TGSLIM-L-066',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (67,19,'One Size','Black','AC-PUMA-TGBAG-OneSize-067',5);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (68,20,'M','White','AC-NIKE-SOCKS-M-068',3);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (69,20,'L','White','AC-NIKE-SOCKS-L-069',3);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (70,21,'5','White / Blue','AC-ADI-UCLBALL-5-070',5);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (71,22,'10 oz','Black / White','GL-ADI-HYB100-10oz-071',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (72,22,'12 oz','Black / White','GL-ADI-HYB100-12oz-072',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (73,23,'8','Black / Green','GL-PUMA-FUTURE-8-073',2);

INSERT OR IGNORE INTO product_variants(variant_id,product_id,size,color,sku,stock_qty) VALUES (74,23,'9','Black / Green','GL-PUMA-FUTURE-9-074',2);

INSERT OR IGNORE INTO promo_codes(promo_code_id,code,discount_type,discount_value,minimum_order_piasters,usage_limit,used_count,is_active) VALUES
(1,'WELCOME10','percentage',10,0,100,1,1),(2,'SAVE100','fixed',10000,300000,50,0,1);

INSERT OR IGNORE INTO orders(order_id,order_number,user_id,customer_name,customer_email,customer_phone,shipping_address,shipping_city,subtotal_piasters,discount_piasters,total_piasters,promo_code_id,status,payment_method,payment_status,created_at) VALUES
(1,'SS-2026-00001',2,'Demo Customer','customer@sportsstore.local','01000000002','Smouha, Alexandria','Alexandria',849000,84900,764100,1,'delivered','simulated_card','paid','2026-12-10 12:00:00'),
(2,'SS-2026-00002',2,'Demo Customer','customer@sportsstore.local','01000000002','Smouha, Alexandria','Alexandria',650000,0,650000,NULL,'processing','cash_on_delivery','pending','2026-12-15 15:00:00');

INSERT OR IGNORE INTO order_items(order_item_id,order_id,product_id,variant_id,product_name_snapshot,variant_snapshot,quantity,unit_price_piasters,line_total_piasters) VALUES
(1,1,1,1,'Real Madrid 25/26 Home Jersey','M / White',1,734930,734930),
(2,1,13,49,'Nike Sportswear Club Men’s T-Shirt','M / Court Blue',1,119900,119900),
(3,2,14,52,'Nike Pegasus 41 Running Shoes','40 / White / Red',1,650000,650000);

INSERT OR IGNORE INTO promo_redemptions(redemption_id,promo_code_id,user_id,order_id) VALUES (1,1,2,1);

INSERT OR IGNORE INTO supplier_orders(supplier_order_id,supplier_order_number,supplier_id,status,notes,created_at) VALUES
(1,'PO-2026-00001',2,'pending','Demo purchase order awaiting delivery.','2026-12-16 09:00:00'),
(2,'PO-2026-00002',3,'received','Sample supplier delivery already received.','2026-12-12 09:00:00');

INSERT OR IGNORE INTO supplier_order_items(supplier_order_item_id,supplier_order_id,variant_id,quantity_ordered,unit_cost_piasters) VALUES
(1,1,55,2,600000),(2,2,67,3,150000);

INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES
(1,1,'sale',-1,'order',1,'Historical demo sale','2026-12-10 12:00:00'),
(2,67,'supplier_receipt',3,'supplier_order',2,'Historical demo receipt','2026-12-12 09:00:00');

INSERT OR IGNORE INTO contact_messages(message_id,name,email,subject,message) VALUES (1,'Demo Customer','customer@sportsstore.local','Product enquiry','Please let me know when the running shoes are available.');

-- Latest sourced club-shirt refresh (2026-12-17). Retail prices marked verified are copied from the linked official Egypt store listings; all other EGP values remain demonstration prices.
UPDATE products SET name_en='Real Madrid 26/27 Home Jersey',name_ar='قميص ريال مدريد الأساسي 2026/27',description_en='adidas 2026/27 Real Madrid home jersey. The current home design uses a white base with green detailing. This is a fan jersey listing; no authenticity claim is made for any third-party image.',description_ar='قميص ريال مدريد الأساسي من أديداس لموسم 2026/27، بتصميم أبيض وتفاصيل خضراء. لا يتضمن هذا السجل ادعاءً بأصالة أي صورة من طرف ثالث.',price_piasters=999900,price_basis='verified' WHERE product_id=1;
UPDATE product_images SET image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/58818239653a439e909b01e9822f4ac6_9366/JZ7206_01_laydown.jpg',source_page='https://www.adidas.com.eg/en/real-madrid-26-27-home-jersey/JZ7206.html',alt_text='Real Madrid 26/27 Home Jersey' WHERE product_id=1;

UPDATE products SET name_en='FC Barcelona 26/27 Home Jersey',name_ar='قميص برشلونة الأساسي 2026/27',description_en='Nike 2026/27 FC Barcelona home replica jersey in the club’s garnet and blue colours. Official FC Barcelona Store listing shows the 26/27 home collection.',description_ar='قميص نايكي الأساسي لبرشلونة لموسم 2026/27 بألوان النادي الأزرق والأحمر الداكن. صفحة متجر برشلونة الرسمي تعرض مجموعة الموسم 26/27.',price_piasters=790000,price_basis='verified' WHERE product_id=2;
UPDATE product_images SET image_url='https://www.prodirectsport.us/cdn/shop/files/1053713_main.jpg?v=1782892083',source_page='https://store.fcbarcelona.com/en-eg/products/fc-barcelona-home-bkshirt-26-27-uwcl',alt_text='FC Barcelona 26/27 Home Jersey' WHERE product_id=2;

UPDATE products SET name_en='Manchester United 26/27 Home Jersey',name_ar='قميص مانشستر يونايتد الأساسي 2026/27',description_en='adidas 2026/27 Manchester United home jersey in red. The adidas Egypt football jersey listing includes the 26/27 home shirt.',description_ar='قميص أديداس الأساسي لمانشستر يونايتد لموسم 2026/27 باللون الأحمر. يتضمن كتالوج أديداس مصر قميص الفريق للموسم الحالي.',price_piasters=999900,price_basis='verified' WHERE product_id=3;
UPDATE product_images SET image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/7d4fa00129a04494b7a0bfc8c57e76e0_9366/KA6871_01_laydown.jpg',source_page='https://www.adidas.com.eg/en/manchester-united-26-27-home-jersey/KA6871.html',alt_text='Manchester United 26/27 Home Jersey' WHERE product_id=3;

UPDATE products SET name_en='Liverpool FC 26/27 Home Jersey',name_ar='قميص ليفربول الأساسي 2026/27',description_en='adidas 2026/27 Liverpool FC home jersey in red. The linked adidas Egypt catalog lists the 26/27 home shirt.',description_ar='قميص أديداس الأساسي لليفربول لموسم 2026/27 باللون الأحمر. يعرض كتالوج أديداس مصر قميص الموسم الحالي.',price_piasters=999900,price_basis='verified' WHERE product_id=4;
UPDATE product_images SET image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/9e2c7c33dfe64adf8f5eb1d7b2b4f8c9_9366/KA6852_01_laydown.jpg',source_page='https://www.adidas.com.eg/en/liverpool-fc-26-27-home-jersey/KA6852.html',alt_text='Liverpool FC 26/27 Home Jersey' WHERE product_id=4;

UPDATE products SET name_en='Manchester City 26/27 Home Jersey',name_ar='قميص مانشستر سيتي الأساسي 2026/27',description_en='PUMA 2026/27 Manchester City replica home jersey with a sky-blue gradient design. The official Manchester City store identifies this as the 26/27 home jersey.',description_ar='قميص بوما الأساسي لمانشستر سيتي لموسم 2026/27 بتدرج من اللون السماوي. متجر مانشستر سيتي الرسمي يحدد هذا التصميم باعتباره قميص الموسم 26/27.',price_piasters=520000,price_basis='demonstration' WHERE product_id=5;
UPDATE product_images SET image_url='https://shop.mancity.com/dw/image/v2/BDWJ_PRD/on/demandware.static/-/Sites-master-catalog-MAN/default/dw778ac4d3/images/large/701242784001_pp_01_mcfc.png?sh=1600&sm=fit&sw=1600',source_page='https://shop.mancity.com/en/manchester-city-home-jersey-2026-27/701242784-teamlightblue-icyblue.html',alt_text='Manchester City 26/27 Home Jersey' WHERE product_id=5;

UPDATE products SET name_en='Bayern Munich 26/27 Home Jersey',name_ar='قميص بايرن ميونخ الأساسي 2026/27',description_en='adidas 2026/27 FC Bayern Munich home jersey in red. The official FC Bayern store lists the Men Jersey Home 26-27 range.',description_ar='قميص أديداس الأساسي لبايرن ميونخ لموسم 2026/27 باللون الأحمر. يعرض متجر بايرن ميونخ الرسمي مجموعة قمصان الموسم 26/27.',price_piasters=680000,price_basis='demonstration' WHERE product_id=6;
UPDATE product_images SET image_url='https://number10.store/cdn/shop/files/JZ3070_1_APPAREL_Photography_FrontCenterView_transparent.png?v=1778333329',source_page='https://number10.store/products/fc-bayern-munich-authentic-home-shirt-26-27',alt_text='Bayern Munich 26/27 Home Jersey' WHERE product_id=6;

UPDATE products SET name_en='Paris Saint-Germain 26/27 Home Jersey',name_ar='قميص باريس سان جيرمان الأساسي 2026/27',description_en='Nike 2026/27 Paris Saint-Germain Stadium Home replica jersey in blue and red. Nike’s current home-jersey catalog lists the PSG 26/27 shirt.',description_ar='قميص نايكي الأساسي لباريس سان جيرمان لموسم 2026/27 باللونين الأزرق والأحمر. يعرض كتالوج نايكي الحالي قميص الفريق للموسم 26/27.',price_piasters=480000,price_basis='demonstration' WHERE product_id=7;
UPDATE product_images SET image_url='https://sc3.locondo.jp/contents/commodity_image/NI/NI1757EM079708_1_l.jpg',source_page='https://www.nike.com/w/full-price-dri-fit-home-jerseys-32dxrz3a41ez4an3xz9yxts',alt_text='Paris Saint-Germain 26/27 Home Jersey' WHERE product_id=7;

UPDATE products SET name_en='Juventus 26/27 Home Jersey',name_ar='قميص يوفنتوس الأساسي 2026/27',description_en='adidas Juventus 2026/27 home jersey in the traditional black-and-white design. The official Juventus Store lists the 26/27 home shirt, product code JU26A01.',description_ar='قميص أديداس الأساسي ليوفنتوس لموسم 2026/27 بالتصميم التقليدي الأسود والأبيض. يعرض متجر يوفنتوس الرسمي قميص الموسم برمز المنتج JU26A01.',price_piasters=620000,price_basis='demonstration' WHERE product_id=8;
UPDATE product_images SET image_url='https://www.cosmossport.gr/3262030-product_large/adidas-juventus-26-27-home-jersey.jpg',source_page='https://www.cosmossport.gr/el/539937-adidas-juventus-26-27-home-jersey.html',alt_text='Juventus 26/27 Home Jersey' WHERE product_id=8;

UPDATE products SET name_en='AC Milan 26/27 Home Jersey',name_ar='قميص إيه سي ميلان الأساسي 2026/27',description_en='PUMA AC Milan 2026/27 home jersey with the club’s red-and-black stripes. The official AC Milan Store lists the 26/27 home authentic jersey.',description_ar='قميص بوما الأساسي لإيه سي ميلان لموسم 2026/27 بخطوط النادي الحمراء والسوداء. يعرض متجر ميلان الرسمي القميص الأساسي للموسم.',price_piasters=550000,price_basis='demonstration' WHERE product_id=9;
UPDATE product_images SET image_url='https://images.puma.com/image/upload/f_auto%2Cq_auto%2Cw_2000%2Cb_rgb%3AFAFAFA/global/784121/01/fnd/BRA/fmt/png',source_page='https://store.acmilan.com/en-gb/products/acm-home-authentic-jersey?variant=55392663798133',alt_text='AC Milan 26/27 Home Jersey' WHERE product_id=9;

UPDATE products SET name_en='Chelsea FC 26/27 Home Jersey',name_ar='قميص تشيلسي الأساسي 2026/27',description_en='Nike Chelsea FC 2026/27 Stadium Home replica jersey in royal blue. Nike’s current home-jersey catalog lists the Chelsea 26/27 home shirt.',description_ar='قميص نايكي الأساسي لتشيلسي لموسم 2026/27 باللون الأزرق الملكي. يعرض كتالوج نايكي الحالي قميص تشيلسي للموسم 26/27.',price_piasters=480000,price_basis='demonstration' WHERE product_id=10;
UPDATE product_images SET image_url='https://cdn.shopify.com/s/files/1/0764/4325/5025/files/Nike-Mens-Chelsea-FC-2026-27-Stadium-Home-II1904-453-main.jpg?v=1782973220&width=2048',source_page='https://www.nike.com/w/full-price-dri-fit-home-jerseys-32dxrz3a41ez4an3xz9yxts',alt_text='Chelsea FC 26/27 Home Jersey' WHERE product_id=10;

UPDATE products SET name_en='Al Ahly SC 26/27 Home Jersey',name_ar='قميص الأهلي الأساسي 2026/27',description_en='adidas Al-Ahly SC 26/27 home jersey listing. adidas Egypt lists the current Al-Ahly SC home shirt; the displayed third-party image is attributed separately.',description_ar='قميص الأهلي الأساسي من أديداس لموسم 2026/27. يعرض موقع أديداس مصر قميص الأهلي الحالي، مع توثيق مصدر الصورة الخارجية بشكل منفصل.',price_piasters=699900,price_basis='verified' WHERE product_id=11;
UPDATE product_images SET image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/2bafb9d8d1844a76a5edbbfd00f18f9e_9366/KZ0960_01_laydown.jpg',source_page='https://www.adidas.com.eg/en/al-ahly-sc-26-27-home-jersey/KZ0960.html',alt_text='Al Ahly SC 26/27 Home Jersey' WHERE product_id=11;

UPDATE products SET name_en='Zamalek SC 2026 Home Jersey',name_ar='قميص الزمالك الأساسي 2026',description_en='Zamalek SC 2026 white home jersey with red horizontal stripes. The linked product listing identifies it as the 2026 home jersey; no unsupported season or licensing claim is added.',description_ar='قميص الزمالك الأبيض الأساسي لعام 2026 بخطوط حمراء أفقية. صفحة المنتج المشار إليها تسميه قميص 2026، لذلك لا نضيف موسمًا أو ادعاء ترخيص غير موثق.',price_piasters=179000,price_basis='demonstration' WHERE product_id=12;
UPDATE product_images SET image_url='https://africastoreas.com/storage/app/public/product/2025-09-20-68ce98cfdbf44.webp',source_page='https://africastoreas.com/product/zamalek-home-jersey-2026-igxIPI',alt_text='Zamalek SC 2026 Home Jersey' WHERE product_id=12;

-- Align the historical sample order header with its two item lines.
UPDATE orders SET subtotal_piasters=854830,discount_piasters=85483,total_piasters=769347 WHERE order_id=1;
UPDATE order_items SET product_name_snapshot='Real Madrid 25/26 Home Jersey',variant_snapshot='S / White' WHERE order_item_id=1;
UPDATE order_items SET variant_snapshot='S / Court Blue' WHERE order_item_id=2;

-- Opening sample stock balances. The two preceding movement rows represent one historical sale and one supplier receipt.
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (3,1,'admin_adjustment',3,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (4,2,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (5,3,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (6,4,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (7,5,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (8,6,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (9,7,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (10,8,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (11,9,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (12,10,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (13,11,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (14,12,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (15,13,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (16,14,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (17,15,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (18,16,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (19,17,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (20,18,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (21,19,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (22,20,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (23,21,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (24,22,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (25,23,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (26,24,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (27,25,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (28,26,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (29,27,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (30,28,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (31,29,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (32,30,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (33,31,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (34,32,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (35,33,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (36,34,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (37,35,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (38,36,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (39,37,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (40,38,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (41,39,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (42,40,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (43,41,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (44,42,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (45,43,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (46,44,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (47,45,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (48,46,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (49,47,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (50,48,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (51,49,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (52,50,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (53,51,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (54,52,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (55,53,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (56,54,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (57,55,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (58,56,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (59,57,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (60,58,'admin_adjustment',1,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (61,59,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (62,60,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (63,61,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (64,62,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (65,63,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (66,64,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (67,65,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (68,66,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (69,67,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (70,68,'admin_adjustment',3,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (71,69,'admin_adjustment',3,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (72,70,'admin_adjustment',5,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (73,71,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (74,72,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (75,73,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');
INSERT OR IGNORE INTO stock_movements(stock_movement_id,variant_id,movement_type,quantity_change,reference_type,reference_id,note,created_at) VALUES (76,74,'admin_adjustment',2,'opening_balance',NULL,'Opening sample stock balance','2026-12-01 09:00:00');

-- Explicit price-source references for products whose listed EGP prices were verified.
UPDATE products SET price_source_url='https://www.adidas.com.eg/en/real-madrid-26-27-home-jersey/JZ7206.html' WHERE product_id=1;
UPDATE products SET price_source_url='https://store.fcbarcelona.com/en-eg/products/fc-barcelona-home-bkshirt-26-27-uwcl' WHERE product_id=2;
UPDATE products SET price_source_url='https://www.adidas.com.eg/en/manchester-united-26-27-home-jersey/KA6871.html' WHERE product_id=3;
UPDATE products SET price_source_url='https://www.adidas.com.eg/en/liverpool-fc-26-27-home-jersey/KA6852.html' WHERE product_id=4;
UPDATE products SET price_source_url='https://www.adidas.com.eg/en/al-ahly-sc-26-27-home-jersey/KZ0960.html' WHERE product_id=11;

UPDATE products SET price_basis='demonstration' WHERE product_id=19;

-- AHAM catalog expansion and local photo migration. Safe for existing databases; does not adjust existing stock or orders.
BEGIN IMMEDIATE;
CREATE TEMP TABLE aham_new_skus(sku TEXT PRIMARY KEY);
UPDATE product_images SET image_url='/static/uploads/products/jer-real-2526.webp',source_page='https://www.adidas.com.eg/en/real-madrid-26-27-home-jersey/JZ7206.html' WHERE is_primary=1 AND image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/58818239653a439e909b01e9822f4ac6_9366/JZ7206_01_laydown.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='JER-REAL-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-real-2526.webp',p.name_en,'https://www.adidas.com.eg/en/real-madrid-26-27-home-jersey/JZ7206.html',1,0 FROM products p WHERE p.sku='JER-REAL-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-bar-2526.webp',source_page='https://store.fcbarcelona.com/en-eg/products/fc-barcelona-home-bkshirt-26-27-uwcl' WHERE is_primary=1 AND image_url='https://www.prodirectsport.us/cdn/shop/files/1053713_main.jpg?v=1782892083' AND product_id=(SELECT product_id FROM products WHERE sku='JER-BAR-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-bar-2526.webp',p.name_en,'https://store.fcbarcelona.com/en-eg/products/fc-barcelona-home-bkshirt-26-27-uwcl',1,0 FROM products p WHERE p.sku='JER-BAR-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-mun-2526.webp',source_page='https://surf.soccerpost.com/products/adid-ka6871-adidas-manchester-united-26-27-home-jersey-mufred-launch-5-29-26' WHERE is_primary=1 AND image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/7d4fa00129a04494b7a0bfc8c57e76e0_9366/KA6871_01_laydown.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='JER-MUN-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-mun-2526.webp',p.name_en,'https://surf.soccerpost.com/products/adid-ka6871-adidas-manchester-united-26-27-home-jersey-mufred-launch-5-29-26',1,0 FROM products p WHERE p.sku='JER-MUN-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-liv-2526.webp',source_page='https://www.ultrafootball.com/products/liverpool-fc-26-27-home-jersey-ka6852' WHERE is_primary=1 AND image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/9e2c7c33dfe64adf8f5eb1d7b2b4f8c9_9366/KA6852_01_laydown.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='JER-LIV-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-liv-2526.webp',p.name_en,'https://www.ultrafootball.com/products/liverpool-fc-26-27-home-jersey-ka6852',1,0 FROM products p WHERE p.sku='JER-LIV-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-mci-2526.webp',source_page='https://shop.mancity.com/en/manchester-city-home-jersey-2026-27/701242784-teamlightblue-icyblue.html' WHERE is_primary=1 AND image_url='https://shop.mancity.com/dw/image/v2/BDWJ_PRD/on/demandware.static/-/Sites-master-catalog-MAN/default/dw778ac4d3/images/large/701242784001_pp_01_mcfc.png?sh=1600&sm=fit&sw=1600' AND product_id=(SELECT product_id FROM products WHERE sku='JER-MCI-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-mci-2526.webp',p.name_en,'https://shop.mancity.com/en/manchester-city-home-jersey-2026-27/701242784-teamlightblue-icyblue.html',1,0 FROM products p WHERE p.sku='JER-MCI-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-bay-2526.webp',source_page='https://number10.store/products/fc-bayern-munich-authentic-home-shirt-26-27' WHERE is_primary=1 AND image_url='https://number10.store/cdn/shop/files/JZ3070_1_APPAREL_Photography_FrontCenterView_transparent.png?v=1778333329' AND product_id=(SELECT product_id FROM products WHERE sku='JER-BAY-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-bay-2526.webp',p.name_en,'https://number10.store/products/fc-bayern-munich-authentic-home-shirt-26-27',1,0 FROM products p WHERE p.sku='JER-BAY-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-psg-2526.webp',source_page='https://www.nike.com/w/full-price-dri-fit-home-jerseys-32dxrz3a41ez4an3xz9yxts' WHERE is_primary=1 AND image_url='https://sc3.locondo.jp/contents/commodity_image/NI/NI1757EM079708_1_l.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='JER-PSG-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-psg-2526.webp',p.name_en,'https://www.nike.com/w/full-price-dri-fit-home-jerseys-32dxrz3a41ez4an3xz9yxts',1,0 FROM products p WHERE p.sku='JER-PSG-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-juv-2526.webp',source_page='https://www.cosmossport.gr/el/539937-adidas-juventus-26-27-home-jersey.html' WHERE is_primary=1 AND image_url='https://www.cosmossport.gr/3262030-product_large/adidas-juventus-26-27-home-jersey.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='JER-JUV-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-juv-2526.webp',p.name_en,'https://www.cosmossport.gr/el/539937-adidas-juventus-26-27-home-jersey.html',1,0 FROM products p WHERE p.sku='JER-JUV-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-mil-2526.webp',source_page='https://store.acmilan.com/en-gb/products/acm-home-authentic-jersey?variant=55392663798133' WHERE is_primary=1 AND image_url='https://images.puma.com/image/upload/f_auto%2Cq_auto%2Cw_2000%2Cb_rgb%3AFAFAFA/global/784121/01/fnd/BRA/fmt/png' AND product_id=(SELECT product_id FROM products WHERE sku='JER-MIL-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-mil-2526.webp',p.name_en,'https://store.acmilan.com/en-gb/products/acm-home-authentic-jersey?variant=55392663798133',1,0 FROM products p WHERE p.sku='JER-MIL-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-che-2526.webp',source_page='https://www.nike.com/w/full-price-dri-fit-home-jerseys-32dxrz3a41ez4an3xz9yxts' WHERE is_primary=1 AND image_url='https://cdn.shopify.com/s/files/1/0764/4325/5025/files/Nike-Mens-Chelsea-FC-2026-27-Stadium-Home-II1904-453-main.jpg?v=1782973220&width=2048' AND product_id=(SELECT product_id FROM products WHERE sku='JER-CHE-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-che-2526.webp',p.name_en,'https://www.nike.com/w/full-price-dri-fit-home-jerseys-32dxrz3a41ez4an3xz9yxts',1,0 FROM products p WHERE p.sku='JER-CHE-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-ahl-2526.webp',source_page='https://www.cairo24.com/2465692' WHERE is_primary=1 AND image_url='https://assets.adidas.com/images/w_1880%2Cf_auto%2Cq_auto/2bafb9d8d1844a76a5edbbfd00f18f9e_9366/KZ0960_01_laydown.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='JER-AHL-2526');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-ahl-2526.webp',p.name_en,'https://www.cairo24.com/2465692',1,0 FROM products p WHERE p.sku='JER-AHL-2526' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/jer-zam-home.webp',source_page='https://store.zamaleksc.com/products/juan-bezerra-home-jersey-from-nike' WHERE is_primary=1 AND image_url='https://africastoreas.com/storage/app/public/product/2025-09-20-68ce98cfdbf44.webp' AND product_id=(SELECT product_id FROM products WHERE sku='JER-ZAM-HOME');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-zam-home.webp',p.name_en,'https://store.zamaleksc.com/products/juan-bezerra-home-jersey-from-nike',1,0 FROM products p WHERE p.sku='JER-ZAM-HOME' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/ts-nike-club.webp',source_page='https://www.nike.ae/en/sportswear-club-mens-t-shirt/NKFD1184-476.html' WHERE is_primary=1 AND image_url='https://www.nike.ae/dw/image/v2/BDVB_PRD/on/demandware.static/-/Sites-akeneo-master-catalog/default/dw14a39c30/nk/736/3/b/8/9/3/7363b893_0465_488d_be04_a4fa446dffe5.jpg?q=100&sh=700&sm=fit&strip=false&sw=700' AND product_id=(SELECT product_id FROM products WHERE sku='TS-NIKE-CLUB');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ts-nike-club.webp',p.name_en,'https://www.nike.ae/en/sportswear-club-mens-t-shirt/NKFD1184-476.html',1,0 FROM products p WHERE p.sku='TS-NIKE-CLUB' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/sh-nike-peg41.webp',source_page='https://www.nike.ae/en/pegasus-41-mens-road-running-shoes/NKFD2722-101.html' WHERE is_primary=1 AND image_url='https://irunsg.com/cdn/shop/files/main-1110x740.psd-2024-10-18T152520.985_1024x1024.png?v=1729236350' AND product_id=(SELECT product_id FROM products WHERE sku='SH-NIKE-PEG41');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/sh-nike-peg41.webp',p.name_en,'https://www.nike.ae/en/pegasus-41-mens-road-running-shoes/NKFD2722-101.html',1,0 FROM products p WHERE p.sku='SH-NIKE-PEG41' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/sh-adi-ub5.webp',source_page='https://en-qa.sssports.com/adidas-mens-ultraboost-5-running-shoes/4067889477817.html' WHERE is_primary=1 AND image_url='https://en-qa.sssports.com/dw/image/v2/BDVB_PRD/on/demandware.static/-/Sites-akeneo-master-catalog/default/dwff57c40b/sss/SSS2/A/D/I/D/8/SSS2_ADID8813_4067889477688_1.jpg?sh=700&sm=fit&sw=700' AND product_id=(SELECT product_id FROM products WHERE sku='SH-ADI-UB5');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/sh-adi-ub5.webp',p.name_en,'https://en-qa.sssports.com/adidas-mens-ultraboost-5-running-shoes/4067889477817.html',1,0 FROM products p WHERE p.sku='SH-ADI-UB5' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/sh-puma-fut8.webp',source_page='https://www.prodirectsport.us/products/puma-future-8-ultimate-firm-ground-heat-fire-puma-black-ravish-adult-cleats-1035499' WHERE is_primary=1 AND image_url='https://www.prodirectsport.us/cdn/shop/files/1035499_main.jpg?v=1774362079' AND product_id=(SELECT product_id FROM products WHERE sku='SH-PUMA-FUT8');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/sh-puma-fut8.webp',p.name_en,'https://www.prodirectsport.us/products/puma-future-8-ultimate-firm-ground-heat-fire-puma-black-ravish-adult-cleats-1035499',1,0 FROM products p WHERE p.sku='SH-PUMA-FUT8' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/sh-adi-ent22.webp',source_page='https://aggressivesoccer.com/products/adidas-entrada-22-shorts' WHERE is_primary=1 AND image_url='https://aggressivesoccer.com/cdn/shop/files/1_db5510e3-633e-4aef-b801-29a25c03c050.jpg?v=1745777765&width=1946' AND product_id=(SELECT product_id FROM products WHERE sku='SH-ADI-ENT22');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/sh-adi-ent22.webp',p.name_en,'https://aggressivesoccer.com/products/adidas-entrada-22-shorts',1,0 FROM products p WHERE p.sku='SH-ADI-ENT22' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/pt-puma-tgslim.webp',source_page='https://www.unisportstore.com/training-pants/puma-training-trousers-teamgoal-puma-blackpuma-white/338049/' WHERE is_primary=1 AND image_url='https://thumblr.uniid.it/product/338049/1a517adefadc.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='PT-PUMA-TGSLIM');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/pt-puma-tgslim.webp',p.name_en,'https://www.unisportstore.com/training-pants/puma-training-trousers-teamgoal-puma-blackpuma-white/338049/',1,0 FROM products p WHERE p.sku='PT-PUMA-TGSLIM' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/ac-puma-tgbag.webp',source_page='https://uk.puma.com/uk/en/pd/teamgoal-football-backpack/090239' WHERE is_primary=1 AND image_url='https://cdn.plutosport.com/a/ProductMedia/Puma/P.PUMA.BACK.8619/090239-01_g1.jpg?33=&profile=product_base_image' AND product_id=(SELECT product_id FROM products WHERE sku='AC-PUMA-TGBAG');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ac-puma-tgbag.webp',p.name_en,'https://uk.puma.com/uk/en/pd/teamgoal-football-backpack/090239',1,0 FROM products p WHERE p.sku='AC-PUMA-TGBAG' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/ac-nike-socks.webp',source_page='https://www.jeanjail.com.au/products/everyday-cush-crew-sock-3pk-white' WHERE is_primary=1 AND image_url='https://www.jeanjail.com.au/cdn/shop/files/NikeEverydayCushionedCrewSock3PairsWhite.jpg?crop=center&height=1200&v=1760670297&width=1200' AND product_id=(SELECT product_id FROM products WHERE sku='AC-NIKE-SOCKS');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ac-nike-socks.webp',p.name_en,'https://www.jeanjail.com.au/products/everyday-cush-crew-sock-3pk-white',1,0 FROM products p WHERE p.sku='AC-NIKE-SOCKS' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/ac-adi-uclball.webp',source_page='https://www.adidas.co.uk/ucl-league-25-26-league-stage-boxed-ball/JP1548.html' WHERE is_primary=1 AND image_url='https://assets.adidas.com/images/h_2000%2Cf_auto%2Cq_auto%2Cfl_lossy%2Cc_fill%2Cg_auto/19884713b26146c2a4f95f287884ebc6_9366/UCL_League_25-26_League_Stage_Boxed_Ball_White_JP1548_01_00_standard.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='AC-ADI-UCLBALL');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ac-adi-uclball.webp',p.name_en,'https://www.adidas.co.uk/ucl-league-25-26-league-stage-boxed-ball/JP1548.html',1,0 FROM products p WHERE p.sku='AC-ADI-UCLBALL' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/gl-adi-hyb100.webp',source_page='https://www.hobbybox.ie/p/adidas-hybrid-100-boxing-gloves' WHERE is_primary=1 AND image_url='https://hobbybox.fi/media/catalog/product/a/d/adidas-hybrid-100-nyrkkeilyhanskat_2.jpg?image-type=image&store=hobby_ie' AND product_id=(SELECT product_id FROM products WHERE sku='GL-ADI-HYB100');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/gl-adi-hyb100.webp',p.name_en,'https://www.hobbybox.ie/p/adidas-hybrid-100-boxing-gloves',1,0 FROM products p WHERE p.sku='GL-ADI-HYB100' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
UPDATE product_images SET image_url='/static/uploads/products/gl-puma-future.webp',source_page='https://store.shopping.yahoo.co.jp/futaba/041807-04.html' WHERE is_primary=1 AND image_url='https://www.elpalaciodehierro.com/on/demandware.static/-/Sites-palacio-master-catalog/default/dwa3fb3d43/images/43208456/large/43208456_x1.jpg' AND product_id=(SELECT product_id FROM products WHERE sku='GL-PUMA-FUTURE');
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/gl-puma-future.webp',p.name_en,'https://store.shopping.yahoo.co.jp/futaba/041807-04.html',1,0 FROM products p WHERE p.sku='GL-PUMA-FUTURE' AND NOT EXISTS (SELECT 1 FROM product_images pi WHERE pi.product_id=p.product_id);
INSERT INTO aham_new_skus SELECT 'TS-NIKE-LEGEND' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='TS-NIKE-LEGEND');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'TS-NIKE-LEGEND','Nike Dri-FIT Legend Fitness T-Shirt','تيشيرت نايكي دراي فيت ليجند','Lightweight sweat-wicking training tee with a relaxed fit and ribbed neck.','تيشيرت تدريب خفيف يساعد على التخلص من العرق بقصة مريحة وياقة محبوكة.',1,1,1,NULL,139900,'demonstration',1 FROM aham_new_skus WHERE sku='TS-NIKE-LEGEND';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ts-nike-legend.webp','Nike Dri-FIT Legend Fitness T-Shirt','https://www.nike.com/t/dri-fit-legend-mens-fitness-t-shirt-JmKL0d/DX0989-451',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='TS-NIKE-LEGEND';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'S','Navy','TS-NIKE-LEGEND-V1',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='TS-NIKE-LEGEND';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'M','Navy','TS-NIKE-LEGEND-V2',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='TS-NIKE-LEGEND';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'L','Navy','TS-NIKE-LEGEND-V3',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='TS-NIKE-LEGEND';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'XL','Navy','TS-NIKE-LEGEND-V4',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='TS-NIKE-LEGEND';
INSERT INTO aham_new_skus SELECT 'JER-REAL-AWAY-2627' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='JER-REAL-AWAY-2627');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'JER-REAL-AWAY-2627','Real Madrid 26/27 Away Jersey','قميص ريال مدريد الاحتياطي 2026/27','Deep green adidas supporter jersey with tonal pattern, club crest and white trim.','قميص جماهيري أخضر داكن من أديداس بتصميم منقوش وشعار النادي وتفاصيل بيضاء.',2,1,2,'Real Madrid',699900,'demonstration',2 FROM aham_new_skus WHERE sku='JER-REAL-AWAY-2627';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/jer-real-away-2627.webp','Real Madrid 26/27 Away Jersey','https://shop.realmadrid.com/en/collections/jerseys-kits-away-mens',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='JER-REAL-AWAY-2627';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'S','Dark Green','JER-REAL-AWAY-2627-V1',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='JER-REAL-AWAY-2627';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'M','Dark Green','JER-REAL-AWAY-2627-V2',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='JER-REAL-AWAY-2627';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'L','Dark Green','JER-REAL-AWAY-2627-V3',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='JER-REAL-AWAY-2627';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'XL','Dark Green','JER-REAL-AWAY-2627-V4',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='JER-REAL-AWAY-2627';
INSERT INTO aham_new_skus SELECT 'SH-PUMA-VN3' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='SH-PUMA-VN3');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'SH-PUMA-VN3','PUMA Velocity NITRO 3 Running Shoes','حذاء بوما فيلوسيتي نيترو 3 للجري','Road-running shoe with breathable mesh, responsive NITRO cushioning and rubber outsole.','حذاء للجري بسطح شبكي جيد التهوية وتوسيد نيترو ونعل مطاطي.',3,2,3,NULL,549900,'demonstration',3 FROM aham_new_skus WHERE sku='SH-PUMA-VN3';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/sh-puma-vn3.webp','PUMA Velocity NITRO 3 Running Shoes','https://www.kickscrew.com/products/puma-velocity-nitro-3-white-sun-stream-377748-09',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-VN3';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'40','White / Orange','SH-PUMA-VN3-V1',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-VN3';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'41','White / Orange','SH-PUMA-VN3-V2',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-VN3';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'42','White / Orange','SH-PUMA-VN3-V3',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-VN3';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'43','White / Orange','SH-PUMA-VN3-V4',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-VN3';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'44','White / Orange','SH-PUMA-VN3-V5',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-VN3';
INSERT INTO aham_new_skus SELECT 'SH-NIKE-VAPOR16' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='SH-NIKE-VAPOR16');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'SH-NIKE-VAPOR16','Nike Mercurial Vapor 16 Academy Football Boots','حذاء نايكي ميركوريال فايبر 16 أكاديمي','Light blue football boots with a textured upper and traction plate for firm ground.','حذاء كرة قدم أزرق فاتح بسطح نسيجي ونعل بمسامير للملاعب الطبيعية.',1,2,4,NULL,479900,'demonstration',1 FROM aham_new_skus WHERE sku='SH-NIKE-VAPOR16';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/sh-nike-vapor16.webp','Nike Mercurial Vapor 16 Academy Football Boots','https://www.templodelfutbol.com.ar/botines-nike-mercurial-vapor-16-academy-fg-hombre-fq8374400/p?srsltid=AfmBOop-qjjEKnh8uqKKksVzwIgYh99pmgI2piVjBgnWOlAwJxLbKD_X',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-NIKE-VAPOR16';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'40','Light Blue','SH-NIKE-VAPOR16-V1',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-NIKE-VAPOR16';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'41','Light Blue','SH-NIKE-VAPOR16-V2',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-NIKE-VAPOR16';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'42','Light Blue','SH-NIKE-VAPOR16-V3',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-NIKE-VAPOR16';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'43','Light Blue','SH-NIKE-VAPOR16-V4',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-NIKE-VAPOR16';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'44','Light Blue','SH-NIKE-VAPOR16-V5',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-NIKE-VAPOR16';
INSERT INTO aham_new_skus SELECT 'SH-PUMA-IFINAL' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='SH-PUMA-IFINAL');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'SH-PUMA-IFINAL','PUMA individualFINAL Football Shorts','شورت بوما إنديفيدوال فاينال لكرة القدم','Lightweight black and pink football shorts with drawcord waist and zip pockets.','شورت كرة قدم خفيف بالأسود والوردي برباط خصر وجيوب بسحاب.',3,3,5,NULL,119900,'demonstration',3 FROM aham_new_skus WHERE sku='SH-PUMA-IFINAL';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/sh-puma-ifinal.webp','PUMA individualFINAL Football Shorts','https://pe.puma.com/pe/es/pd/short-de-f%C3%BAtbol-individualfinal-para-hombre/659266.html',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-IFINAL';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'S','Black / Pink','SH-PUMA-IFINAL-V1',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-IFINAL';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'M','Black / Pink','SH-PUMA-IFINAL-V2',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-IFINAL';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'L','Black / Pink','SH-PUMA-IFINAL-V3',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-IFINAL';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'XL','Black / Pink','SH-PUMA-IFINAL-V4',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='SH-PUMA-IFINAL';
INSERT INTO aham_new_skus SELECT 'PT-ADI-TIRO24' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='PT-ADI-TIRO24');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'PT-ADI-TIRO24','adidas Tiro 24 Training Pants','بنطال أديداس تيرو 24 للتدريب','Tapered black football training pants with side stripes, zip pockets and ankle zips.','بنطال تدريب أسود بقصة متدرجة وخطوط جانبية وجيوب وسحابات عند الكاحل.',2,3,6,NULL,249900,'demonstration',2 FROM aham_new_skus WHERE sku='PT-ADI-TIRO24';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/pt-adi-tiro24.webp','adidas Tiro 24 Training Pants','https://www.adidas.ae/en/tiro-24-training-pants/IP1952.html',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='PT-ADI-TIRO24';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'S','Black / White','PT-ADI-TIRO24-V1',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='PT-ADI-TIRO24';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'M','Black / White','PT-ADI-TIRO24-V2',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='PT-ADI-TIRO24';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'L','Black / White','PT-ADI-TIRO24-V3',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='PT-ADI-TIRO24';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'XL','Black / White','PT-ADI-TIRO24-V4',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='PT-ADI-TIRO24';
INSERT INTO aham_new_skus SELECT 'AC-NIKE-BRASILIA' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='AC-NIKE-BRASILIA');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'AC-NIKE-BRASILIA','Nike Brasilia 9.5 Training Backpack (24L)','حقيبة ظهر نايكي برازيليا 9.5 سعة 24 لتر','Black training backpack with padded straps, zipped compartments and bottle pockets.','حقيبة ظهر رياضية سوداء بأحزمة مبطنة وحجرات بسحاب وجيوب للزجاجات.',1,4,7,NULL,219900,'demonstration',1 FROM aham_new_skus WHERE sku='AC-NIKE-BRASILIA';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ac-nike-brasilia.webp','Nike Brasilia 9.5 Training Backpack (24L)','https://www.nike.sa/en/brasilia-9.5-training-backpack-medium-24l/NKDH7709-010.html',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-NIKE-BRASILIA';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'24 L','Black','AC-NIKE-BRASILIA-V1',8 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-NIKE-BRASILIA';
INSERT INTO aham_new_skus SELECT 'AC-ADI-CREW' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='AC-ADI-CREW');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'AC-ADI-CREW','adidas Cushioned Crew Socks (3-Pair Pack)','جوارب أديداس مبطنة (3 أزواج)','Three pairs of cushioned crew socks with ribbed cuffs in assorted neutral colours.','ثلاثة أزواج من الجوارب المبطنة بأساور محبوكة وألوان محايدة متنوعة.',2,4,8,NULL,84900,'demonstration',2 FROM aham_new_skus WHERE sku='AC-ADI-CREW';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ac-adi-crew.webp','adidas Cushioned Crew Socks (3-Pair Pack)','https://www.adidas.ae/en/cushioned-sportswear-crew-socks-3-pair-pack/KC9624.html',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-ADI-CREW';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'S','Assorted','AC-ADI-CREW-V1',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-ADI-CREW';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'M','Assorted','AC-ADI-CREW-V2',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-ADI-CREW';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'L','Assorted','AC-ADI-CREW-V3',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-ADI-CREW';
INSERT INTO aham_new_skus SELECT 'AC-NIKE-ACADEMY' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='AC-NIKE-ACADEMY');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'AC-NIKE-ACADEMY','Nike Academy Football','كرة قدم نايكي أكاديمي','White and orange training football with a textured panel construction for consistent flight.','كرة قدم تدريب باللونين الأبيض والبرتقالي بتصميم ألواح محكمة لمسار طيران منتظم.',1,4,9,NULL,179900,'demonstration',1 FROM aham_new_skus WHERE sku='AC-NIKE-ACADEMY';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/ac-nike-academy.webp','Nike Academy Football','https://soccerworld.com.au/products/nike-academy-whitetotal-orangeblack',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-NIKE-ACADEMY';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'4','White / Orange','AC-NIKE-ACADEMY-V1',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-NIKE-ACADEMY';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'5','White / Orange','AC-NIKE-ACADEMY-V2',6 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='AC-NIKE-ACADEMY';
INSERT INTO aham_new_skus SELECT 'GL-ADI-HYB200' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='GL-ADI-HYB200');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'GL-ADI-HYB200','adidas Hybrid 200 Leather Boxing Gloves','قفازات ملاكمة أديداس هايبرد 200 جلد','Padded leather boxing gloves in black and white with secure hook-and-loop wrist straps.','قفازات ملاكمة جلدية مبطنة بالأسود والأبيض مع أربطة معصم محكمة.',2,5,10,NULL,379900,'demonstration',2 FROM aham_new_skus WHERE sku='GL-ADI-HYB200';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/gl-adi-hyb200.webp','adidas Hybrid 200 Leather Boxing Gloves','https://us.adidascombatsports.com/products/adidas-hybrid-200-leather-boxing-gloves-and-kickboxing-gloves',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-HYB200';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'10 oz','Black / White','GL-ADI-HYB200-V1',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-HYB200';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'12 oz','Black / White','GL-ADI-HYB200-V2',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-HYB200';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'14 oz','Black / White','GL-ADI-HYB200-V3',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-HYB200';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'16 oz','Black / White','GL-ADI-HYB200-V4',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-HYB200';
INSERT INTO aham_new_skus SELECT 'GL-ADI-PRED' WHERE NOT EXISTS(SELECT 1 FROM products WHERE sku='GL-ADI-PRED');
INSERT INTO products(sku,name_en,name_ar,description_en,description_ar,brand_id,category_id,subcategory_id,team_name,price_piasters,price_basis,supplier_id) SELECT 'GL-ADI-PRED','adidas Predator Training Goalkeeper Gloves','قفازات حارس مرمى أديداس بريداتور للتدريب','Neon yellow training gloves with a grippy palm and adjustable wrist closure.','قفازات تدريب لحراس المرمى باللون الأصفر الفاقع مع كف مانح للتماسك وإغلاق معصم قابل للتعديل.',2,5,11,NULL,169900,'demonstration',2 FROM aham_new_skus WHERE sku='GL-ADI-PRED';
INSERT INTO product_images(product_id,image_url,alt_text,source_page,is_primary,sort_order) SELECT p.product_id,'/static/uploads/products/gl-adi-pred.webp','adidas Predator Training Goalkeeper Gloves','https://www.barcin.com/adidas-predator-training-ss24-unisex-kaleci-eldiveni-sari-siyah-turuncu-2/',1,0 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-PRED';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'7','Yellow / Black','GL-ADI-PRED-V1',1 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-PRED';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'8','Yellow / Black','GL-ADI-PRED-V2',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-PRED';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'9','Yellow / Black','GL-ADI-PRED-V3',3 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-PRED';
INSERT INTO product_variants(product_id,size,color,sku,stock_qty) SELECT p.product_id,'10','Yellow / Black','GL-ADI-PRED-V4',2 FROM products p JOIN aham_new_skus n ON n.sku=p.sku WHERE p.sku='GL-ADI-PRED';
INSERT INTO stock_movements(variant_id,movement_type,quantity_change,reference_type,reference_id,note) SELECT v.variant_id,'admin_adjustment',v.stock_qty,'opening_balance',p.product_id,'AHAM opening sample balance' FROM product_variants v JOIN products p USING(product_id) JOIN aham_new_skus n ON p.sku=n.sku WHERE v.stock_qty>0;
DROP TABLE aham_new_skus;
INSERT OR IGNORE INTO schema_migrations(migration_key) VALUES('aham_catalog_v1');
COMMIT;
