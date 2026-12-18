// Generated from the user's labeled PM question bank (questions.csv, 2026-12-18).
// One question per line: question<TAB>type[|type]. Types follow PMCompetency raw values.
// Category mapping: Product Sense/App Critique/Product Design -> productSense;
// Behavioral/Cross-Functional/People/Project Management -> behavioral; Product Strategy -> productStrategy;
// Analytical/Data Analysis/Statistics -> analytical; Execution/Program Sense -> execution;
// Estimation -> estimation; System Design/Technical/AI/ML/Concept/Coding/SQL -> technical.
// "Uncategorized" rows are left out. Counts: analytical 427, behavioral 573, estimation 82, execution 246, productSense 685, productStrategy 423, technical 300

enum LabeledQuestionBank {
    static let raw = #"""
What's your favorite product and why?	productSense
How would you improve YouTube’s recommendation algorithm?	productSense|productStrategy
Design a system to track reviews abuse on Amazon.com.	productSense|analytical|technical
How would you enhance Instagram Stories?	productSense
How would you improve a water bottle?	productSense
Design a product for borrowing and lending.	productSense
Design a birthday app.	productSense
Design a product to help people start exercising again.	productSense
How would you design parking features on Google Maps?	productSense
Design a washing machine for Google.	productSense
Design Instagram.	productSense|technical
Design an evaluation framework for ads ranking.	productSense|technical
How would you build a Facebook product for blood donation?	productSense|technical
Imagine you're a PM for Meta. Design a product for Volunteering. What would you build? Why?	productSense
How would you improve Spotify?	productSense
Design a product that helps people find contractors.	productSense|productStrategy
Design Netflix for kids.	productSense
Design a garage door opener.	productSense
Design a fire alarm for the deaf.	productSense
Design a product to help travelers at airports. How would you go about building it?	productSense|productStrategy
Design an Amazon locker.	productSense
Imagine you're the VP of the Pixel phone and your goal is to make it the best phone it can be in the next 3 years. How would you do it?	productSense|productStrategy
Design a LinkedIn for blue collar workers.	productSense
Design an educational product for YouTube.	productSense
Design a product for air travelers.	productSense
How would you design an AI evaluation system for resumes?	productSense|technical
How would you improve Google Maps?	productSense
You're a PM for Facebook Travel. What would you build?	productSense
Design a podcast platform.	productSense
Design a rideshare product or feature specifically for senior citizens.	productSense
Design Uber for schools.	productSense|technical
How would you improve Spotify as a podcast app?	productSense
How would you build any product using Gen AI?	productSense|productStrategy
Design an autonomous driving car for the elderly.	productSense
Design a time machine.	productSense
You're a PM for Apple Maps. How would you win market share? If it already has all features, how would you market it?	productSense|productStrategy
How would you improve Google Calendar?	productSense
You have invented a memory machine. Go to market.	productSense|productStrategy
You're a PM at Meta. Design a product for musicians.	productSense
Design a next-generation elevator.	productSense
How would you build a product for movies on Facebook?	productSense
Design a new feature for WhatsApp group messages.	productSense
Design a Meta product for space travel.	productSense
You're a PM for Facebook Feed. How would you decide if you should split the page into separate tabs for friends and non-friends content?	productSense|productStrategy|analytical
You're a PM at YouTube Music. How would you 10x its monthly users in the next 5 years?	productSense
Only 1 in 5 riders tips their driver after a ride. How would you improve this?	productSense
How would you increase user engagement as a PM for Spotify?	productSense|analytical|execution
Should Uber launch an 'Uber for Kids' service? If so, how would you design it?	productSense
How would you improve Uber?	productSense|productStrategy
Redesign the airport experience.	productSense
How would you disrupt the travel industry?	productSense
Imagine you are PM in Google's hardware team and are building a new e-book reader which has access to the best hardware, software and content. What would you build?	productSense
What's your least favorite product and why?	productSense
Design a new feature for YouTube.	productSense
Design an app for renting bicycles.	productSense
If you have allocated budget, how would you solve the climate crisis problem?	productSense|productStrategy|analytical
How would you improve Google Assistant?	productSense
How would you improve Gmail?	productSense|technical
Design an AI product for a ride sharing app.	productSense|technical
You're a PM for Meta. Design a product for group travel.	productSense
Design a gardening product for Meta.	productSense
How would you reduce cancellations on Uber?	productSense|analytical|execution
Design an AI agent for a streaming service.	productSense|technical
Design a communication app for children.	productSense
Design a meditation app.	productSense|technical
Design a physical product for Airbnb.	productSense
How would you improve Stripe Payments?	productSense
Design Oculus for the blind.	productSense
Design a product that encourages people to read more.	productSense
You're redesigning Capital One's Instant Push Notifications (IPN) system, moving from multiple screens to a single view. How would you improve the user experience?	productSense
Imagine there's a remote part of Earth where Google Maps doesn't exist. How would you go about designing Google Maps for that area?	productSense|technical
What is your favorite Google product and how would you improve it?	productSense
Design a banking app for kids.	productSense
You have text-to-music capabilities. How would you productize it?	productSense|technical
Brainstorm a product idea with the help of AI.	productSense|technical
How many ads should Facebook Newsfeed display?	productSense|estimation
Design an app for an amusement park.	productSense
Design a Retrieval-Augmented Generation (RAG) system to help TikTok’s content moderation team detect and handle misinformation.	productSense|technical
How would you design a travel booking app?	productSense|technical
How would you improve the worst post-booking experience for OpenTable?	productSense
How would you improve YouTube?	productSense
How would you design safeguards for an AI system that can take actions on behalf of a user?	productSense|technical
Design a refrigerator for kids.	productSense
What signals would you use to improve Meta's News Feed relevance?	productSense|productStrategy|technical
Design an educational product for Instagram.	productSense
Design a smart shoe.	productSense
Imagine you're a startup founder and a VC asked you to build a company in the space of an AI career coaching. What would you build?	productSense|technical
Design a touchscreen table for a restaurant.	productSense
Write a PRD for any Databricks product.	productSense
How would you work cross-functionally to strategize, design, and implement virtual debit and credit cards for Capital One?	productSense
Design a vending machine for hotels, and estimate the market size in your hometown.	productSense
Build a travel product for Google.	productSense
Design TurboTax.	productSense|technical
How would you improve your favorite product?	productSense
Design a refrigerator for blind people.	productSense
Why do you like ChatGPT? Who are its users, what metrics would you use to track its success, and how would you improve it?	productSense|behavioral|productStrategy|analytical
Imagine you're the PM for a major airline and you're responsible for improving customer satisfaction in baggage claim. What metrics would you define and why?	productSense|analytical
Design an ATM for London's Heathrow Airport.	productSense
Design an AI data product.	productSense|technical
Identify a product with untapped potential. Propose three new features for this product and outline how you would assess their effectiveness.	productSense|productStrategy
You're a PM for Lyft. How would you improve ride quality?	productSense
Design a product for theme parks.	productSense
Design an autonomous vehicle for work commuting.	productSense
Design a tablet for a restaurant.	productSense
Design an agentic AI system to power customer support for Spotify.	productSense
You're a PM for Tesla. Design the Tesla app for the Apple Watch.	productSense
How would you prevent 'bad' content from being uploaded to a social media platform?	productSense
Design a dashboard that helps sales leaders monitor their product's performance.	productSense|analytical
Design a product for house-switching when traveling.	productSense
Design a fundraising product.	productSense
What are your top three favorite apps? How would you improve one of them?	productSense|execution
Design a solution to map unmapped places in Google Maps.	productSense
Design an educational product for Meta.	productSense
Design a vending machine for a hotel lobby.	productSense
Design Lyft for kids.	productSense
Design an art-related product for Meta.	productSense
Design the SMS API for Twilio.	productSense|technical
How would you improve Facebook Events?	productSense
Design a timer system.	productSense|technical
How would you enhance the email notification experience for Facebook users who are tagged in photos?	productSense
Design a food delivery app for restaurant owners and food vendors.	productSense
Design Airbnb for office spaces.	productSense
How would you improve Netflix?	productSense
Design a platform for users to enjoy art.	productSense
Design a personalized user experience for Paytm, a payments and financial services app.	productSense
What is the product that you dislike the most and why?	productSense
How would you improve the Capital One mobile app?	productSense
Design a washing machine for Gen Z.	productSense
Describe the worst customer experience possible with Ticketmaster, Turo, or a major hotel chain. Then, identify a north-star metric and propose an MVP solution.	productSense
How would you improve the Doordash post-order experience?	productSense
Design an investment app for blue collar workers.	productSense
Design a product for parenting.	productSense
How would you improve the post-booking experience for TaskRabbit?	productSense
Design YouTube.	productSense|technical
Design an elevator.	productSense
How would you upgrade a product of your choice?	productSense
You're a PM for Google Photos, how would you build the Yearly Recap feature?	productSense|execution
Design ads for blind people.	productSense
How would you improve retention for the Adobe Mobile Scan app?	productSense|productStrategy
How would you create a marketing strategy for a Google bus	productSense|productStrategy
What is an example of a poorly designed product? How would you improve it?	productSense
Design a product for farms.	productSense
How many messages does Gmail receive per second?	productSense|estimation
Design a payment system.	productSense|technical
Design a fitness app.	productSense
Design a healthcare product for Meta.	productSense
How would you build an audio product for Facebook?	productSense|technical
Design a product for museums.	productSense
Design an app for Meta's smart glasses.	productSense
Name three bad products. Then, pick one to improve.	productSense
How would you improve your favorite music application?	productSense|behavioral
Design a fitness app for Facebook.	productSense
Design a travel product for Instagram.	productSense
Imagine you had all the geo-data in the world and no privacy concerns, what would you build?	productSense|productStrategy
How would you improve Google Drive?	productSense
Design a product roadmap for Netflix Ads.	productSense|productStrategy
As a PM for Mastercard, design a product for restaurants to switch to a purchase order system that reduces labor costs.	productSense
Design a product for gardeners.	productSense
How would you solve transportation for large events?	productSense|productStrategy
Design a microwave for children.	productSense
Design Netflix for dogs.	productSense
Tell us about an app you don't like to use. How would you improve the app?	productSense
Improve the worst post-booking experience for Ticketmaster.	productSense
Design a product that helps people learn to play musical instruments.	productSense
What device would you build to use OpenAI models in public settings like a hotel?	productSense|productStrategy
Tell me about a software product that you recently had a bad experience with and why you felt that way as a user.	productSense|behavioral|execution
Design a parking solution for one of your favourite navigation apps.	productSense
Imagine you're a PM for Facebook. Design a product for teens.	productSense
Build a celebrity engagement marketplace product.	productSense
How would you define human agency?	productSense|productStrategy
Design a feature surrounding hashtags for Instagram. How would you make hashtags engaging?	productSense
How would you improve the worst post-booking experience at an airline?	productSense
You're the CEO of an AI startup. Google offers you $1B in funding. What product would you build?	productSense|productStrategy
How would you build a tool to authenticate products sold on TikTok Shop?	productSense
Imagine you're a PM for Alaska Airlines. How would you improve the in-flight experience for customers?	productSense
Improve your favorite product with AI.	productSense|technical
Design a self-driving car solution for kids.	productSense
Design a mortgage app.	productSense
How would you measure success for Facebook Reels?	productSense
Design a product for airports.	productSense
How would you improve the Amazon shopping experience?	productSense|productStrategy
How would you integrate social features into the Coinbase platform?	productSense
As Robinhood, how would you disrupt the mortgage industry?	productSense|productStrategy
Design a new volunteer feature in the Facebook app.	productSense
Improve the post-booking experience for Turo.	productSense
What challenges do consumers face with online purchases, and how would you solve them?	productSense|productStrategy
Design a solution for borrowing and lending on Facebook.	productSense|technical
Why would a car have a mirror mounted on its bonnet as part of its design?	productSense
Design TikTok for the elderly.	productSense|execution
As an Uber PM, how would you increase revenue for Uber?	productSense|productStrategy
How would you improve walmart.com?	productSense
How can you enhance the grocery shopping experience?	productSense
As a PM at a vending machine company, design a new line of vending machines for hotels and motels.	productSense
You're a PM at an airline. Describe the worst possible post-booking experience.	productSense
Choose your favorite product and explain how you would improve it.	productSense
How would you improve the Capital One website?	productSense
You're on the LA 2028 Olympic Games organizing committee. What product would you build?	productSense
Design a camera for the elderly.	productSense
Develop a roadmap to drive engagement from small business owners for Apple Maps.	productSense|productStrategy
Design a product for chefs to speed up the cooking process.	productSense
How would you improve Venmo? What features would you build and why?	productSense
Design a video streaming app for senior citizens.	productSense
Design a product for parking, not related to Facebook.	productSense
Build a product for art lovers.	productSense
You're a PM for Facebook Sports. What would you build?	productSense|behavioral
As a Product Manager for Meta, what product would you create to address climate change?	productSense
Design an elevator for blind users.	productSense|technical
Design Google Maps for kids.	productSense
Design a lending library for communities.	productSense|technical
How would you set metrics for a Roblox feature?	productSense|analytical
You're a PM for a video conferencing app. What success metrics would you define for this app?	productSense|analytical|execution
What technical elements are involved in implementing a per-transaction limit for the virtual card feature?	productSense|technical
How would you determine which features to include in a Minimum Viable Product (MVP)?	productSense|productStrategy
Given the increase in travel-related content and the trend of 'revenge travel' post-COVID, design a new product for the travel space.	productSense
Roblox is collaborating with Build-A-Bear. Design a product for this experience.	productSense
As a PM for Netflix, how would you increase watch time on TVs?	productSense
Enhance any fintech app of your choice for visually impaired users.	productSense
Name a physical product you bought in the past year. Why did you choose it and what makes it exceptional?	productSense|behavioral
Design a free product. How would you monetize it?	productSense|technical
Prototype a tool that helps aggregate and analyze feedback so you can derive meaningful results from the feedback that you receive.	productSense|analytical
As a PM for JPMorgan Chase's Payments Developer Portal, design a new feature to improve customer adoption.	productSense
Design an art solution for Instagram.	productSense
You're a PM at the Department of Motor Vehicles (DMV). What improvements would you make to their services?	productSense|productStrategy
What is a non-technical product you frequently use? How would you improve it?	productSense
How would you improve Uber Eats?	productSense
How would you improve airport passengers' experience to address the pain point of time spent at the airport?	productSense
Design an app for newcomers in a city to find doctors.	productSense|technical
How would you redesign the worst experience on Ticketmaster to improve it?	productSense
Design a product for celebrity engagement.	productSense
You're a PM at Trader Joe's and you find that sales revenues are down. Design the experience for users based on competitors like Blue Apron.	productSense
How would you improve Netflix's Help experience using AI?	productSense
Design a cookbook app.	productSense
Design a digital library to encourage kids to read.	productSense
How would you improve the DMV?	productSense
Design an app to use Portal Camera.	productSense|technical
How would you improve Facebook Marketplace?	productSense|technical
Design a crosswalk.	productSense
How would you design a Gemini AI email summarizer?	productSense|technical
How would you improve Facebook Groups to increase community feeling?	productSense
Imagine a teleportation machine that can teleport humans for 100 meters. How would you monetize it? What are the use cases?	productSense|productStrategy
Design a financial product for kids.	productSense
How would you detect fake reviews using machine learning?	productSense|technical
Design a Search Engine for Kids	productSense
You're a PM for Maps. What product would you build in Maps specifically for farmers?	productSense
Design a platform that matches people wanting to learn skills with relevant mentors.	productSense
How would you design a hyperlocal feature for Facebook?	productSense
Design a product for roofers.	productSense
What is your favorite non-Google product and how would you improve it?	productSense
What is the most innovative thing you have ever done?	productSense|behavioral
Design an ATM for the blind.	productSense
Tell me about a time when you worked well on a team.	productSense|behavioral
How would you improve the National Park Service?	productSense
Meta wants to build a product for handymen like plumbers and carpenters. How would you design it?	productSense|execution
What parameters would you consider when designing UberPool?	productSense
Design a listening product for Meta.	productSense
You're a PM at Wikipedia. What product should you build next?	productSense
You're PM at Meta. Design a fundraising product for a cause.	productSense
Design a smartphone for blind people.	productSense
How would you design Facebook?	productSense
You are a PM at Uber. How would you expand business to target elderly users?	productSense
How would you improve the experience at a DMV?	productSense
What's your favorite fitness product, and what would you do if you found that its users dropped off after 3 months?	productSense|analytical|execution
Design a better grocery shopping experience.	productSense
How would you design a game for a popular Netflix reality show?	productSense
Imagine you're a PM for Meta. Design a product for hobbyists (eg. gardening)	productSense
What's your favorite non-tech product that you use frequently?	productSense
Choose Chrome or Android and tell me why it was built.	productSense|productStrategy
How would you increase engagement for Spotify?	productSense|productStrategy
What are the key differences between Tiktok, Instagram, and Youtube?	productSense
Design a distributed database system, for example, Kafka.	productSense|technical
You're a PM for a large car manufacturer. Should the company use Generative AI or large language models in its products and workflows?	productSense
How would you redesign the Coinbase App to accommodate 10x the number of cryptocurrencies?	productSense
Design Lyft for college students.	productSense
What would you do if you were the PM for Ticketmaster's post-booking experience?	productSense|productStrategy
Design an international crypto remittance product.	productSense
You're a PM at Meta. Design a product for skill sharing.	productSense
As a PM for TikTok, design the user journey for third-party services (e.g., restaurants and shops) integrated into the app.	productSense
You are a Google PM in charge of the next Android keynote product announcement in 3 years. What would you build?	productSense|productStrategy
As part of the Netflix PM team, how would you investigate the issue of 1 million inactive but paying users?	productSense|analytical|execution
You're a PM at Apple Maps. How would you improve the overall user experience?	productSense
Design a direct competitor to your favorite product.	productSense
Given this user funnel, how would you prioritize addressing drop-off points? Come up with design solutions to increase conversion.	productSense|productStrategy|analytical|execution
How would you enhance Google Maps for individuals with disabilities?	productSense
You are the PM for the payments team at Booking.com. How would you introduce cryptocurrency as a new payment method?	productSense|productStrategy
Design a product for collaborative audio transcription/dubbing tool.	productSense
Design a product to improve the national park experience.	productSense
How would you improve iOS for the next 3-5 years?	productSense
Design an app for people moving to a new city.	productSense
Design an elevator for a skyscraper and estimate the number of elevators needed.	productSense|estimation
You're a PM at Meta. What product or feature would you build for small or local businesses?	productSense
Design a bookshelf for children.	productSense
Design a refrigerator for the blind.	productSense
What are the KPIs for push notifications?	productSense|analytical
What is your least favorite product among the ones you use, and how would you improve it?	productSense
Design an alarm clock for children 100 years in the future.	productSense
Let's stay we deployed a model that can read the minds of animals, what would you build?	productSense|productStrategy
Design a product for children at your favorite museum.	productSense
Design LinkedIn for students.	productSense
Design the recommendation engine for Amazon’s homepage.	productSense|productStrategy|technical
Design an ATM for kids.	productSense
As a PM at Microsoft, design a B2B customer support product for them.	productSense
Tell me about a time when you maintained product craft.	productSense|behavioral
What is your favorite product and why? How would you improve it? What considerations and metrics would be involved in rolling out these improvements?	productSense|analytical|execution
Should Meta build it?	productSense|productStrategy
How would you design a 2-sided marketplace app?	productSense|technical
Design Lyft for commuters.	productSense|productStrategy
Describe how you would 10X your favorite product.	productSense|productStrategy
Tell me about an end-to-end product you worked on.	productSense|execution
You're a PM for Meta. How would you build a product that helps users find handypeople?	productSense|productStrategy
You're a PM for Amazon Fulfillment. Your goal is to save warehouse space by optimizing SKUs. How would you recommend similar products to customers on Amazon Prime?	productSense
Uber is planning to launch ride services for children aged 8-12 years in India. What factors would you consider given that kids of this age won't have mobile access? What modifications would you suggest to the rider app experience?	productSense
How would you design the gift card redemption flow?	productSense|technical
How would you implement birth date capture for Meta?	productSense|execution
Design a next-generation elevator if Google were to enter this market.	productSense
You are a PM at Google looking at Microsoft's Xbox gaming and cloud gaming business. How would you evaluate whether this is a business that Google should enter, and what would you build first if so?	productSense|productStrategy
How would you improve the experience at amusement parks?	productSense
How would you improve the Pinterest experience?	productSense|behavioral|execution
How would you improve Zoom?	productSense
As a PM at Open Table, how would you resolve their biggest booking experience issue?	productSense|analytical|execution
You're the PM for Safeway. What product would you build to better serve people's needs?	productSense
Redesign the city park experience.	productSense
Design a gift-giving service for Google. Describe the user interface, technical implementation strategy, go-to-market plan, and estimate the service's total addressable market.	productSense
How would you improve the passenger experience at a major metropolitan airport?	productSense
Tell me about a product you've built.	productSense|behavioral
How would you improve retention on LinkedIn?	productSense|analytical|execution
How would you improve ChatGPT?	productSense
Design an AI system that integrates with a third-party company’s data and workflows.	productSense
As a product manager for Meta, design a product for volunteers.	productSense|technical
Design Airbnb for work.	productSense
You're a PM at Meta. Design a product for users to find a handyman.	productSense
Design a demand signal engine that pulls customer feedback and surfaces what the product team should work on.	productSense|technical
Design a product to address language barriers in India.	productSense
Design a referral system for Netflix to drive its user growth.	productSense
Design E2E experience for elderly travelling through Flights.	productSense
How would you redesign Instagram's DM feature?	productSense
Design a virtual learning experience for Meta Reality Labs that teaches hands-on skills like pottery or welding.	productSense
How would you design an effective chunking strategy for information in a RAG (Retrieval-Augmented Generation) system?	productSense|technical
Design a parking lot.	productSense|technical
Define an MVP for a homepod to be kept in public places.	productSense
Design a product for child care.	productSense
Design a camera for Instagram users.	productSense
Product Sense - Build a product for sports.	productSense
Design a product for handymen for Meta.	productSense
As a PM at Meta, design a product for making restaurant reservations.	productSense|analytical|execution
Design an experimentation platform for Google.	productSense
How do you collect insights and apply them to products?	productSense
What is your favorite Amazon product?	productSense
Design a mobile app to celebrate birthdays.	productSense
How would you improve the dashboard experience for the Coinbase trading platform?	productSense
Design a virtual travel product.	productSense
How would you optimize booking.com to improve conversion rates?	productSense|analytical|execution
Design a voting app.	productSense
Design Whatsapp for either one of 3 segments: senior citizens, families, or businesses.	productSense
How would you improve the Meta Horizon World product?	productSense
Design an AI assistant for Gemini specifically for college students.	productSense
Design a product for the Department of Motor Vehicles (DMV).	productSense
As a PM at Netflix, design something for kids.	productSense
What is your favorite Microsoft product, what do you dislike about it, and how would you improve it?	productSense
How would you design the product experience of an ATM machine at an international airport.	productSense
Design a travel app experience for Meta.	productSense|technical
Design a refrigerator for Meta.	productSense
What's your favorite food ordering app?	productSense|behavioral|productStrategy
How would you improve Shopify for new merchants who have difficulty sourcing products to sell?	productSense|behavioral
Design a task management app for personal use.	productSense
Improve the Apple Watch.	productSense
You're the CPO of a small bricks-and-mortar supermarket chain with no online presence and declining revenue over the last 5-10 years. What would you do?	productSense|behavioral
What are the top 3 apps you consider most effective? Why?	productSense
Design a product for managing and planning budgets.	productSense
Design an app for gardening.	productSense
Design a returns solution for Shopify, considering that most users look for return policies.	productSense
If Facebook wants to enter the podcast space, what would you build?	productSense|productStrategy
Design a product that provides podcast recommendations.	productSense
List three products you're fond of and knowledgeable about. Choose one to explain why you like it, and outline your approach to tailoring this product for a new market segment.	productSense
What is the customer and business value of Capital One shopping?	productSense
Design an AI tool that helps professional consumers.	productSense|productStrategy|execution|technical
Pick any Zynga product and improve it.	productSense
How would you improve the Glean's home page?	productSense
Using AI, what platform would you build to resolve data discrepancies across a luxury hotel chain and improve the customer experience across channels?	productSense|technical
Name your top three favorite products, select one, and outline a plan to scale it by tenfold.	productSense|productStrategy
Reinvent a pillow with 10 new features.	productSense
Design a product for job search on Facebook.	productSense
Design a better experience for attending large events. How would you implement and test it? What would the user experience look like?	productSense
How you would integrate Box with ChatGPT?	productSense
How would you design a system for a healthcare agent that summarizes a patient’s medical history?	productSense|technical
Design a product for the blind visiting the mall.	productSense
LinkedIn Stories is a failed product. What would you have done differently?	productSense
Design a product for managing parking (not limited to cars).	productSense|technical
How would you improve the Facebook feed?	productSense
Design a product to memorialize pets who have passed away.	productSense
How would you enhance the Facebook Birthdays feature?	productSense
Design a product for Facebook to enable charity.	productSense
You're a product manager at Meta. Design a product for hyperlocal experiences.	productSense
Tell me about your favorite product.	productSense
Design the Netflix ads platform.	productSense
How would you increase subscribers to Google One?	productSense|productStrategy
Design a new product that Apple could announce in 5-6 years. What features and innovations would it include, and how would it enhance the current Apple ecosystem?	productSense
As the new head of the Google Hardware division, what is the next big product we're going to build and why? How does this fit into the Google ecosystem? Estimate how many units you will sell in the first year in the US.	productSense|productStrategy|analytical
How would you use a $100M investment from a venture capital firm to build an OLTP database product, making it cost-neutral and generating growth within 5 years?	productSense
Design an app for buying and selling antiques.	productSense
How would you improve retention for a core Meta app?	productSense|execution
Design a Smart Lock for Google.	productSense
Say we want to launch a product for kids. What would you do?	productSense
How would you approach Waymo understanding where road closures are in the world?	productSense|analytical
Design a product to help people feel more rested.	productSense
How would you design a password management tool for children?	productSense
How would you improve the parking experience as a product manager for Google Maps?	productSense
As a PM for an elevator company, how would you design new features to adapt your elevators for skyscrapers, distinguishing them from competitors?	productSense
How would you mitigate negative experiences on OpenTable?	productSense|analytical|execution
Design an analytics platform.	productSense
Pick a random object in your room. How would you redesign it?	productSense
How would you improve engagement on the Venmo Social Feed?	productSense|analytical|execution
Tell me about your design process.	productSense
Imagine you are a PM at an international hotel brand (e.g., Hilton) and you have to create a booking app. What north star metric will you use to measure the success of the app?	productSense|analytical
Design an automated reimbursement system.	productSense
Vibe code a solution to help shop owners get better access to the Shopify marketplace apps.	productSense|technical
Design a podcast app for Facebook.	productSense
If your grocery store’s foot traffic suddenly increased to 10 times its normal capacity, how would you redesign the store layout and operations?	productSense
Design a product for Facebook for the Olympics.	productSense
If you had access to 20 years of geo-related data, such as street view and satellite imagery, what product would you build?	productSense
Design a vending machine for the blind.	productSense|technical
Design an app to search for therapists.	productSense|technical
How would you improve Rover?	productSense
What's your favorite digital or hardware product and why?	productSense
Tell me about the most impactful product you've built.	productSense|behavioral
You're a PM for Instagram. You notice the Month-on-Month retention is down by 20%. What might be happening?	productSense|execution
Design a grocery delivery mobile app.	productSense
You're a PM at Airbnb. Design furniture.	productSense
Describe an interesting product you built.	productSense|behavioral
If the CEO of Google asks for a product that allows meetings in person, what would you create for the next 5-10 years?	productSense|productStrategy
If Mark Zuckerberg asked you to create a product for athletes, what would you build?	productSense
You are a PM at Netflix, design a podcast for Netflix.	productSense
What product should Google build next?	productSense|productStrategy
How would you define the optimal number of ads to show to users on Yelp?	productSense|analytical
As the PM for Instagram Reels, how would you set goals for monetization?	productSense|productStrategy
As a Google PM, how would you design a solution to enhance financial savviness for users?	productSense|execution
Tell me about a bad experience you had with a low-tech product.	productSense
Design a social crypto bank.	productSense|behavioral
You're a PM for Instagram. Improve friend group dynamics and how friends socialize.	productSense
What would you launch for riders to signal when they feel uncomfortable in an Uber?	productSense|productStrategy
Tell me about a time you noticed a product gap that could apply beyond one customer or one incident.	productSense|behavioral
Design an events feature for a kids' messenger app.	productSense|technical
How would you build a tool that verifies customer identities?	productSense
How might you improve Spotify using social features?	productSense|productStrategy
How would you decide between pagination and infinite scroll on a job board?	productSense
Design an MVP for Booking's homepage to improve customer lifetime value.	productSense
Design a new cane.	productSense
A gas station is struggling because of changing local demographics. Diagnose the issue, suggest a tech-y product fix, and make a recommendation.	productSense|productStrategy
Tell me about a SaaS product you really like using.	productSense
Design a product for learning to play musical instruments.	productSense
How should Google partner with the movie industry to enter the streaming space?	productSense|productStrategy
How would you launch a scheduled rides feature for Uber or Lyft?	productSense|analytical|execution
You received user feedback that Yelp's restaurant recommendation is not personal enough. What would you do?	productSense|technical
How would you improve Facebook's timeline?	productSense|technical
Design a social media application for introverts.	productSense
Design a clock for children.	productSense
Design a fashion product for Facebook.	productSense
How would you launch a new product to our existing user base?	productSense|behavioral
Design a smart refrigerator.	productSense|technical
Design a car that can fly vertically.	productSense
Design a product to help people connect better with doctors.	productSense
In Zomato district's app, we want to enable the feature for user special request while making a reservation at restaurant. How will you go around building this?	productSense|technical
Design an online file storage and sharing platform.	productSense|technical
Design a restaurant menu application.	productSense
Design a car for seniors.	productSense
Design a bookshelf for elderly people.	productSense|technical
Pick up any product in the universe, and then explain the end-to-end workings of what happens under the hood.	productSense|technical
Improve Google Maps for grandparents.	productSense
Design a food delivery app including UX for seller app, MVP creation, success metrics, user app flow, and geo-based hotel search.	productSense
What are 4 features you would build for Netflix?	productSense
Design a product at Facebook to improve the layover experience.	productSense
Design a Facebook app to connect users with handymen.	productSense
You're a PM at Uber; design a smartwatch app.	productSense|technical
As a PM at Slack, how would you redesign the product to enter the education sector?	productSense|productStrategy
Improve Google Maps for group travel.	productSense
How would you improve engagement for a social app feature with declining usage?	productSense|execution
Design an app for cinema.	productSense
Design the success criteria for an AI tool.	productSense|analytical
As a product manager at OpenAI, build an enterprise product.	productSense|technical
How would you improve someone's dining experience?	productSense
Design a solution for borrowing and lending goods among neighbors on Facebook.	productSense|technical
You're a PM for Facebook Group Travel on mobile. What would you build?	productSense|technical
Design a Google Pixel Tablet for restaurants.	productSense
Design a privacy control system for a new Alexa ambient sensing feature.	productSense
What's your favorite marketplace app?	productSense
Given Google Search is just a simple text input and hasn't innovated further, how would you improve the user journey from the landing page?	productSense
What two new features would you add to a car garage?	productSense
Design a smart hat.	productSense
Design a product for gardening enthusiasts.	productSense
Design a health app within the Microsoft ecosystem.	productSense|technical
You're a PM for Pão de Açúcar supermarkets. How would you improve the in-store customer experience?	productSense
Design a mobile app for Disney theme parks.	productSense
As the CEO of a healthtech startup, what would you create?	productSense|productStrategy
How would you design UI and UX around AI latency and multimodal features?	productSense|technical
The CEO asks you to design a new ATM specifically for their airport segment. What would you do?	productSense|technical
Design smart furniture for Google.	productSense
A CFO wants to improve HR. What would you do?	productSense|behavioral
You are a PM for a grocery delivery app and need to launch the first version of the app in 3 months. How would you approach this go-to-market strategy?	productSense
Design a recommendation system for Amazon. What key metrics would you use to measure its success?	productSense|analytical|technical
Design better support for friendly returns processes to enhance merchant success.	productSense
How would you improve the Google Photos Sharing feature?	productSense
How would you disrupt the car wash industry?	productSense|productStrategy
Walk me through how you thought about building a past 0-to-1 AI product. What were your learnings and success metrics?	productSense|productStrategy|analytical|execution
What's your favorite e-commerce store?	productSense
Design a Google product for individuals living in retirement homes.	productSense
Explain what Twitter is and its benefits to someone who isn't familiar with technology and social media.	productSense
Design an app for the real estate domain.	productSense
Design an employee onboarding product for SaaS companies.	productSense
What makes a great product?	productSense
How would you approach data curation for an LLM training pipeline?	productSense
You're the PM for Meta's Social Good team. Design a new product to encourage more volunteering.	productSense
Design a grocery list app.	productSense
Design a product or feature for new or expecting parents on Facebook.	productSense
If you were PM for Twitter Spaces, how would you improve it?	productSense
How would you decide between using an open-source model in-house versus a commercial API like OpenAI or Claude?	productSense|technical
Design Uber for laundry.	productSense
You are in charge of building a national park system in a newly formed country; how would you measure success?	productSense
You're a PM at an elevator construction company. Design an elevator for a client.	productSense
Design an order-assignment system for early-stage last-mile food delivery app.	productSense
Should we build a product for borrowing and lending money on Facebook?	productSense
How would you design a coffee machine for use on the International Space Station?	productSense
Reinvent a backpack with 10 new features.	productSense
Design ClassPass for kids.	productSense
Reinvent a trashcan with 10 new features.	productSense
Design an office refrigerator.	productSense
Design a website for pets.	productSense
How would you redesign the gas station experience?	productSense
Why has Google Maps been so successful and what would you build next on this platform?	productSense|behavioral
How would you build a monitoring device for elderly people?	productSense
Design a product for digital well-being.	productSense|technical
Design an ATS system.	productSense
Describe your preferred e-commerce platform and walk me through the user journey.	productSense
How would you improve Houzz?	productSense
Design a video streaming product for senior citizens.	productSense
How can Lyft build a product to improve transportation for patients and how will you monetize it?	productSense|productStrategy
You're a PM for a new device, which is a time machine. How would you design the interface?	productSense|productStrategy
Design an app like Uber for Google's driverless cars targeted at children under 16 years old.	productSense|technical
You work at SFO airport, and the CEO asks you to improve the experience from car drop-off to boarding the plane. What's one recommendation you would make?	productSense
Improve how Slack enables collaboration.	productSense
How would you identify market/product fit for connecting mentors with mentees and validate an MVP in this space?	productSense|analytical
What's your favorite enterprise app?	productSense
As a Facebook PM, what would you do to design a product for hobbies?	productSense
Design an improved version of Google Photos to enhance accessibility for blind users.	productSense
Design a platform for home-chefs.	productSense
Have you tried tools like Lovable?	productSense
Design a vending machine for use in airports.	productSense
How would you build a marketplace for DocuSign apps?	productSense
If Google wants to enter the market for helping people find lost belongings, what should the product look like, and should it be built?	productSense
How would you build a shared laundry experience?	productSense
Design a better alarm clock.	productSense
What's your favorite subscription-based product?	productSense
You are a PM at Swiggy. What would you build for health conscious users?	productSense|productStrategy
Design a bike-sharing system for your city.	productSense
How would you improve OpenTable?	productSense
Create a new product around Strava.	productSense
How would you build a babysitter service for Facebook?	productSense
As a PM for the health team at Meta, design a product for tissue donation.	productSense
How would you improve the search function on Walmart.com?	productSense
Tell me about your favorite product. How would you build its competitor?	productSense|behavioral
What can LLMs enable on smart glasses that makes this a unique AI form factor?	productSense|productStrategy
Design Alexa.	productSense
Can you talk us through a product you've scoped and built? Include the goal and your specific role.	productSense
If there was one recommendation you would make to the product or experience, what would that be?	productSense
Design an investment app.	productSense|technical
Design an app to read books online.	productSense
Tell me about a popular product you use. How would you design a competitor and what features would you prioritize?	productSense
Design something based on a project on your resume.	productSense
Design a studio apartment for 3 people.	productSense|technical
How can LLMs be integrated into Rocket Money's platform?	productSense|technical
You're the PM of a startup for remote-controlled shower water heaters. Define a problem statement and plan an MVP.	productSense
Design a lawn mower.	productSense
Design a financial app aimed at college students.	productSense
Design an app to allow book subscriptions with hard copies.	productSense|technical
Design an ATM system that remains operational during natural disasters.	productSense
Design a product to track animals.	productSense|technical
Open your calendar and walk me through your week, and tell me how that translates to being a product manager.	productSense|behavioral
How would you improve Amazon's homepage?	productSense
Why do you think Facebook built the dating product? How would you measure its overall impact and set North Star metrics?	productSense|analytical
Design pens for children.	productSense
As a PM at a teleconferencing company, design a product for working from home.	productSense
Design a product for junior athletes to connect with their idols.	productSense
What product do you think has good UX design and why?	productSense
Propose a new feature for Perplexity.	productSense
How would you improve the Spotlight feature at Snapchat?	productSense
Design a teleportation device for the year 2050.	productSense
How would you improve your favorite restaurant?	productSense
Design a parking garage for a high-tech shopping center.	productSense
Create an app to increase reading.	productSense|technical
Design a payment system for teenage boys in Italy.	productSense
Design an application to help people find doctors.	productSense
Design an electric car dashboard.	productSense
Design a product for parents to moderate their children's phone and screen usage.	productSense
Tell me about a time when you built an excellent product or feature.	productSense|behavioral
How would you improve TED?	productSense
The same-store sales are declining for one of your local supermarket chains. As a PM, how will you build products and features to serve the need of users?	productSense
Design a feature to locate items.	productSense
Design a smart picture frame.	productSense
Build a sushi factory that sells wholesale sushi boxes.	productSense|technical
How would you improve Indeed?	productSense
How would you design the YouTube landing page?	productSense
If you had a teleportation device, how would you build a product from it?	productSense
You're a PM at a company focused on the grocery shopping experience. How would you build a grocery shopping experience for a couple?	productSense
Tell me about your favorite application. How would you build or integrate it within the Facebook platform?	productSense
Design a product that can predict when someone is getting a paycheck.	productSense|technical
Design a babysitting service at Meta.	productSense
Design a Gemini product for high-stakes actions like sending an email reply or making a financial purchase when the model still fails occasionally. What do you launch?	productSense
How would you build out a feature for Viva Engage?	productSense|productStrategy
How can engagement be improved for the 13-19 age group on Instagram?	productSense
Given the pandemic, how would you build a software product to help parents monitor their child's increasing screen time on laptops and mobiles?	productSense
Design an application that helps users lose weight.	productSense
How would you improve airport layovers?	productSense
Design a product for retailers with the aim of increasing advertiser ROI.	productSense
How do you design Amazon's Choice feature?	productSense
You're the PM of the Apple Watch; how would you design it?	productSense
Build a product automating a three-way matching system for the Procure-to-Pay process, including exceptions handling.	productSense|technical
Design a product to connect college students.	productSense
Design a Time Machine for TuSimple.	productSense
Design a Google Nest/Home for an elderly person.	productSense
You're a PM for a household device. What three features would you recommend and why?	productSense|productStrategy
You are working for a startup to build a product for volunteering.	productSense
You just found a magical artifact that predicts the weather for the next 30 days. As a Google PM, what actions would you take?	productSense
Design a Google-branded inflight entertainment system.	productSense
Design the interior of a fully autonomous car that requires no human interaction.	productSense|technical
How would you build a product for disabled users on LinkedIn?	productSense
Design a wedding registry.	productSense
How would you improve the movie watching experience?	productSense
How would you design a Web browser to increase the sales of your ecommerce company?	productSense
You're a PM at WhatsApp; how would you capture the market for kids during the lockdown period?	productSense
As a product manager for a meditation app for kids with a 3 to 5 star average rating in the Play Store, how would you improve that rating?	productSense
You are at a well-funded startup. Design a solution to solve the problem of parking.	productSense
Design a product to help Facebook employees enhance their learning.	productSense
List your top three favorite products. How will you measure success and mention all possible areas?	productSense|analytical|execution
How do Amazon price tracker tools like Aarabuy work?	productSense
As the Head of Product for a travel incubator, what would you build?	productSense|productStrategy
Design a car stereo.	productSense
As the new CEO of Blue Origin, what actions would you take to make the company break even?	productSense|behavioral
You are a product manager at Facebook working on the news feed. Design a system to determine if Facebook should display an ad or a friend recommendation after every 20 posts in the feed for the users.	productSense
How would you improve Day One?	productSense
What would you suggest to make the iPhone the safest cellphone in the market?	productSense
What project risks are you currently unprepared to address?	productSense|behavioral
How would you improve SSENSE?	productSense
Design an app for a toy remote control car.	productSense
Improve Facebook's Crisis Alert feature.	productSense
You're a PM at a Tech Startup focused on food delivery for companies, what would you design?	productSense
Amazon has noticed that many merchants list products but do not deliver them. How would you solve this problem?	productSense
Design a web app to find a cleaner.	productSense
Design a hair comb for elderly (aged over 65).	productSense
Which enterprise product do you look up to?	productSense
Design a bike program for Google's Mountain View campus.	productSense
Design a product that enables apartment owners to access and manage the usage of shared amenities (e.g. gym, garden, and book club) within their complex?	productSense
What's a tool you think other product managers should use?	productSense
Improve the seller drop-off experience on the GOAT app.	productSense|analytical|execution
You meet the VP of Product in an elevator who suggests Indeed.com should change its results page to infinite scrolling. What would be your next steps?	productSense
Improve ESPN.	productSense
List improvements for Evernote.	productSense
Design an e-commerce website for SLR cameras.	productSense
Design a web app for office workers to book time off.	productSense
Design a better dog bowl.	productSense
You're a PM at LinkedIn. Design features to support India's growing startup ecosystem.	productSense
How would you improve Houseparty?	productSense
How would you make the internet faster?	productSense|technical
How would you identify and address different types of needs in mobile apps?	productSense
You're the Product Manager at Beacon. What would you do to build an in-app chat feature?	productSense
Design a search engine for Instagram.	productSense
As a PM at Exponent, how would you design a system to prevent multiple users from sharing the same account or encourage unique accounts?	productSense
Design a betting/auction platform for auction houses.	productSense
Design a credit card module for kids.	productSense
You're a PM at Swiggy. How would you design a new segment for liquor on Instamart?	productSense
Design a supermarket that caters to older adults.	productSense
As a PM, how would you name conference rooms for a new office so newcomers can easily navigate?	productSense
A potential client asks for a guarantee on a feature’s delivery date. Your team hasn't considered this feature before. What would you do?	productSense
Improve the Oculus Go.	productSense
Design a new communication device for the elderly, capturing 80% of the market, excluding smartphones.	productSense
Design a product to gather user feedback from various other products or services.	productSense
Identify any pain points you've experienced using an airline's mobile app. How would you address them?	productSense
Design an app for an airport that can be monetized.	productSense
Design an open-source content management filtering system governed by a decentralized community.	productSense|technical
How would you simplify the in-person interview process during a global pandemic when you have to visit the recruiter's office?	productSense
Design a 'maker-checker' feature in a finance platform where each manual action requires two individuals: the executor and the approver.	productSense
Tell me about a time when you redesigned the interface of clinical trial software for enhanced user simplicity.	productSense
Would you like to apply design thinking in your future role?	productSense
Design an image sharing product.	productSense
Tell me about a time when you made short-term sacrifices for long-term gains.	behavioral
Tell me about a time when you handled a difficult stakeholder.	behavioral
Tell me about yourself.	behavioral
Tell me about a time you made a mistake.	behavioral
Why do you think we should not hire you?	behavioral
Tell me about a time you disagreed with someone and how you resolved it.	behavioral
How have you adopted AI in your workflows? Walk through examples.	behavioral|technical
How would you respond if your team disagreed with your ideas?	behavioral
Tell me about a time you had a conflict with someone. How did you resolve it and what did you learn?	behavioral
Tell me about something you built end-to-end without relying on others.	behavioral
How would you define the role of a product manager?	behavioral
Tell me about a time when you worked on a project with a tight deadline.	behavioral
Tell me about a time when you solved a complex problem and how you went about it.	behavioral
Tell me about a time you took a calculated risk when speed was critical.	behavioral
Why do you want to switch jobs now?	behavioral
What is the project you are most proud of?	behavioral
You're a PM for Gmail. How would you react to a competing product?	behavioral|productStrategy
Tell me about a time you made a bold and difficult decision.	behavioral
Tell me about the most challenging situation you faced in your career and how you handled it.	behavioral
What product that you led are you most proud of and why?	behavioral
How do you prioritize tasks?	behavioral|execution
How do you prioritize competing features?	behavioral|productStrategy
Tell me about a time when you had to manage a difficult customer.	behavioral
Tell me about a decision you made based on your instincts.	behavioral
Tell me about a time when you raised the bar.	behavioral
Tell me about your past projects.	behavioral
Tell me about a time when you pivoted strategies and stakeholders disagreed.	behavioral
Describe a time when your project failed.	behavioral
Tell me about a time when you proposed an idea that was not agreed on.	behavioral
What was your biggest failure as a product manager?	behavioral
Tell me about a time when you were dissatisfied with the status quo.	behavioral
Tell me about a time when you improved a complex process.	behavioral
Have you worked with AI or generative AI products before?	behavioral|technical
How have you managed risk in a project?	behavioral|execution
Tell me about a time you used your analytical skills to solve a complex problem in a creative way.	behavioral
Describe a situation where you negotiated a win-win outcome.	behavioral
Tell me about a time when you received negative feedback and how you handled it.	behavioral
Tell me about a time when you made a decision without sufficient customer data.	behavioral
Tell me about a time when you faced technical and people challenges simultaneously.	behavioral
Tell me about a time you failed. What would you have done differently?	behavioral
Tell me about a time when you had to make a decision quickly.	behavioral
As a manager, how do you handle trade-offs?	behavioral
Tell me about a time when you used a specific metric to drive change in your department.	behavioral|analytical
Tell me about a time you anticipated the needs of a customer.	behavioral
Can you provide an example of how you manage conflict?	behavioral
Tell me about a time when you had to deal with conflicting priorities with your stakeholders and how you secured alignment with them.	behavioral|execution
Walk me through your resume.	behavioral
Why do you want to work at Anthropic?	behavioral
Tell me about a time when you managed an end-to-end program.	behavioral|execution
Tell me about a time when you dealt with a conflict with engineers.	behavioral
Tell me about a time when you faced a conflict while on a team.	behavioral
Tell me about how you brought a product to market.	behavioral|execution
How do you prioritize features for your engineering team?	behavioral
Tell me about a time you had a problem and had to discover the real cause.	behavioral
How do you manage difficult conversations?	behavioral
How would you explain a technical concept to a non-technical person?	behavioral|technical
Tell me about a time when you had a disagreement with your manager.	behavioral
How would you improve the Revolut hiring process?	behavioral|execution
How do you coach and develop your engineering team?	behavioral
Why do you want to be a Product Manager?	behavioral
Tell me about a time you failed.	behavioral
Tell me about a tough decision you made during a project.	behavioral
Tell me about a time when you made a decision based on data and were wrong.	behavioral
You're a PM in the Onboarding team. You have to increase the conversion of the onboarding funnel by 15% in 3 months.	behavioral|analytical|execution
Tell me about a time when you pushed back against an unreasonable customer request.	behavioral
Tell me about a time when you made a decision with limited data.	behavioral
How do you earn the trust of your team members?	behavioral
Why do you want to work at Google?	behavioral
As the PM for Ads in Facebook Reels, how would you measure success?	behavioral|analytical|execution
Describe a tough situation where you had to step into a leadership role.	behavioral
Tell me about a time when you disagreed with Engineering.	behavioral|technical
Tell me about a time when you had to make an important decision and had to choose between moving forward or gathering more information.	behavioral
What are your strengths and weaknesses as a product manager?	behavioral
Tell me about a time you brought disagreeing teams together.	behavioral
Tell me about your interest in AI.	behavioral|technical
Describe an experience working in a cross-functional team.	behavioral
What are your strengths and weaknesses?	behavioral
Tell me what you know about the Scrum and Agile processes and how you implement them as a product manager.	behavioral
Tell me about a time when you had to mediate a conflict.	behavioral
What would you do if you disagreed with your manager?	behavioral
Your largest customer is advocating for a new feature not in your roadmap. What do you do?	behavioral
Tell me about a time when an employee gave you negative feedback.	behavioral
When you lacked resources, how did you deliver products?	behavioral
What are key skills and types of information a PM should have? What strategies would you use as a PM to understand users?	behavioral|productStrategy
Tell me about a time you had to convince engineers to implement a particular feature.	behavioral
Tell me about a time when you missed a deadline.	behavioral
Tell me about a time when you solved a problem innovatively.	behavioral
Why do you want to work at Meta?	behavioral
Tell me about a technical challenge that you have overcome.	behavioral|technical
How do you create a product roadmap?	behavioral|productStrategy
Set the success metrics for Google Maps.	behavioral|analytical|execution
Tell me about a time when you dealt with a difficult person at work.	behavioral
Tell me about a user need that is not being met by the market. How would you validate a solution for it?	behavioral|productStrategy
Tell me about a time when you used customer feedback to drive innovation.	behavioral
Tell me about a time when you had to solve a difficult problem.	behavioral
How do you handle roadblocks or obstacles?	behavioral
Tell me about a time when you went above and beyond for a customer.	behavioral
Why do you want to work at Apple?	behavioral
What are your weaknesses as a product manager and how do you mitigate them?	behavioral
What's the best and worst performing team you've been on?	behavioral
Why do you want to work at Databricks?	behavioral
What do you think the global booking cancellation rate is at Booking.com, and why?	behavioral|analytical
Tell me about the most complex project you have led.	behavioral
Tell me about a time when you had to make a significant decision without your manager.	behavioral
Walk me through your resume (Tell me about yourself)	behavioral
Tell me about a time when you gained trust.	behavioral
What was the most recent negative feedback you received?	behavioral
How do you resolve conflicting product requirements, and who determines which requirement takes priority?	behavioral|analytical|execution
Tell me about your greatest success.	behavioral
Tell me about a time when data failed you.	behavioral
How would you measure the success of Facebook Live?	behavioral|analytical|execution
Tell me about your biggest failure.	behavioral
Google PM Discussion Board.	behavioral
Describe the most technically complex project you have worked on and explain why it was complex.	behavioral|technical
Describe a challenging project you worked on and what made it difficult.	behavioral
Why do you want to work at OpenAI?	behavioral
Why do you want to work at Revolut?	behavioral
Why do you want to work at Sierra AI?	behavioral
What is your leadership style?	behavioral
What are your weaknesses?	behavioral
Give me three product enhancements for your favorite product.	behavioral
Can you walk me through a failure and how you handled it?	behavioral
Tell me about a mistake you made and what you learned from it.	behavioral
Tell me about a time when you built out a process.	behavioral
Tell me about a time when you failed as a people manager.	behavioral
How have you persuaded others to take action?	behavioral
As a PM, how do you work with your engineering team?	behavioral
Tell me about a time when you led a project from start to finish.	behavioral
Why do you want to work at Microsoft?	behavioral
Tell me about a time when you were creative.	behavioral
How do you measure the success of a project?	behavioral
How would you prioritize solving the worst post-booking experience for TaskRabbit?	behavioral|analytical|execution
Tell me about a time when you had to make a difficult trade-off decision on a roadmap.	behavioral
Tell me about a time when you used data to convince stakeholders.	behavioral
How do you triage issues?	behavioral
Tell me about the accomplishment you are most proud of.	behavioral
Tell me about a time when you had to convince team members on something you proposed.	behavioral
Tell me about a time when you had to handle pressure.	behavioral
Tell me about a time you managed conflicting interests.	behavioral
Explain what a blockchain is as if to a five-year-old.	behavioral|technical
How do you prioritize trade-offs?	behavioral|execution
You're a PM at Google. Your tech lead always plays devil's advocate. How would you handle it?	behavioral
Tell me about a time when you had to break a complex problem down for different cross-functional teams.	behavioral
What's your biggest challenge as a PM, and how did you overcome it?	behavioral
Should Google create a new GCP region in Portugal?	behavioral|productStrategy
Tell me about a time you helped someone else succeed. Have you ever succeeded because of someone else's help?	behavioral
Have you built any end-to-end agentic systems?	behavioral|technical
Tell me about a time when you disagreed or conflicted with leadership.	behavioral
How do you influence without authority?	behavioral
Why should we hire you?	behavioral
Why do you want to work at Stripe?	behavioral
Tell me about a time when you taught yourself a skill.	behavioral
Tell me about a time when you had to deliver negative feedback.	behavioral
Walk through a product you owned end-to-end, the stakeholders you worked with, and the challenges that you faced.	behavioral
Tell me about a time when you knew you weren't going to meet a goal.	behavioral
How will you set goals for your teams?	behavioral|execution
How do you deal with ambiguous situations?	behavioral
What does it mean to excel as a product manager and how can you excel in any team or project?	behavioral
Why do you want to join an AI-first company?	behavioral|technical
How would you manage a latent field failure or bug that impacts customers and increases return rates or support contacts?	behavioral|analytical|execution
Tell me about an impactful project that you led.	behavioral
What parts of OpenAI's mission statement resonate with you?	behavioral
Why do you want to be a PM? What aspects of product management are you most passionate about?	behavioral
Why do you want to work at Visa?	behavioral
How do you consider the impact of your work on the world?	behavioral
Tell me about time you managed risk.	behavioral
Tell me about a time when you exceeded expectations.	behavioral
Tell me about a time when you had to change the direction of a project that was 70% complete.	behavioral
Tell me about a time when your solution was criticized for being something that has been tried before and failed. How did you manage this?	behavioral
Tell me about a time when you questioned the status quo.	behavioral
Tell me about a time you disagreed with a team member.	behavioral
How do you hire your team?	behavioral
You're a PM at Instacart. What would you do to improve retention?	behavioral|analytical|execution
Why do you want to work at Capital One?	behavioral
Why do you want to work at Netflix?	behavioral
Tell me about a project you worked on.	behavioral
Describe your management style and provide examples.	behavioral
How would you explain the role of a product manager to a 4-year-old child?	behavioral
Tell me about a time when you received negative feedback from your manager and how you dealt with it.	behavioral
What makes a good product manager?	behavioral
Tell me about a time you set a product's strategy.	behavioral|productStrategy
Describe a situation where what was best for the company conflicted with what was best for your team.	behavioral
Tell me about a time when you resolved a problem that was outside your team's scope.	behavioral
Why did you leave your last role?	behavioral
How do you think about the tradeoffs between addressing tech debt and shipping new products/features?	behavioral
Why do you want to work at Mastercard?	behavioral
How do you stay up-to-date with the latest developments in AI?	behavioral|technical
How did you get into product management?	behavioral
What is your team management style?	behavioral
Walk me through an end-to-end AI feature you shipped.	behavioral|technical
Tell me about a time when you used data to address a problem.	behavioral|productStrategy
Tell me about a time when you failed at work.	behavioral
Meeting a customer executive for the first time, they question your credentials. How do you respond?	behavioral|execution
Tell me about a time you overcame adversity.	behavioral
Why do you want to work at DoorDash?	behavioral
How would you resolve a disagreement with a colleague?	behavioral
As a Product Manager at TikTok, how would you address user concerns regarding the platform's algorithms being excessively addictive?	behavioral|productStrategy
Tell me a time when you had to work with another person.	behavioral
How do you normally do discovery on customer problems?	behavioral
Tell me about a time when you failed to launch a product.	behavioral
You're the CEO of a healthtech startup with technology that can detect 20 deadly diseases. How would you approach this?	behavioral|productStrategy
Tell me about a time when you had to prioritize between quality and speed.	behavioral
How do you handle projects outside your expertise area?	behavioral|productStrategy
Tell me about a time data was the north star metric and how the analysis was performed.	behavioral|analytical
Tell me about a time when you had to motivate a team after a demoralizing event.	behavioral
How do you prioritize and structure roadmaps, deciding what to build and when?	behavioral
Provide an example of a complex problem you solved.	behavioral|analytical
With one engineer and one week, how would you prioritize competing demands from multiple enterprise customers?	behavioral
Tell me something that's not in your resume.	behavioral
Describe the differences between a product manager, project manager, and scrum master.	behavioral
What are you looking for in your next opportunity?	behavioral
Tell me about a time a teammate's actions led to unexpected results. What did you do about it?	behavioral
Tell me about a time when you influenced a product roadmap.	behavioral
Explain the most complex product you have built.	behavioral|technical
Tell me about your current role.	behavioral
What is one boring but necessary task you have done in your past role?	behavioral
One of your teammates isn't practicing inclusivity or valuing diversity. What do you do?	behavioral
How would you prioritize multiple requests from different teams?	behavioral|productStrategy
Tell me about one of the most complex projects you've been involved in.	behavioral
Tell me about a time in your career when you faced ambiguity.	behavioral
Determine if we should launch a feature of Instagram Store that allows purchases without logging in.	behavioral|analytical|execution
What is your playbook for managing different stakeholder opinions?	behavioral
How do you communicate technical project needs to non-technical teams?	behavioral
Your engineers feel demotivated by your new roadmap. What would you do to re-engage them on your product?	behavioral
How would your team describe you?	behavioral
What are you passionate about?	behavioral
How do you encourage collaboration among cross-functional teams?	behavioral|execution
Tell me about a time when you made a prioritization tradeoff.	behavioral
What would make you delay a major launch even under executive pressure?	behavioral
Tell me about a decision you made based on a metric you were tracking.	behavioral
Tell me about a technical product you worked on.	behavioral|technical
Why are you interested in FinTech?	behavioral
Among the following PM traits, which is your greatest strength and which is your greatest weakness: working with engineering, execution, ideation and visioning, working with design, working with metrics?	behavioral
Tell me about a project where you prioritized the customer.	behavioral
How would you create a three-year roadmap as head of product?	behavioral|productStrategy
A cross-functional team which your feature delivery is dependent on is not working at the expected pace. How would you handle this?	behavioral
Tell me about a time when a project did not go as expected.	behavioral
How would you manage a project with numerous stakeholders, diverse opinions, and an unclear goal?	behavioral
What platform/framework are you using to prioritize the features in your backlog?	behavioral
Tell me about a time you stepped in to help a struggling teammate.	behavioral
Why do you want to work at TikTok?	behavioral
How do you contribute to diversity and inclusion?	behavioral
Tell me about a time when you had to find a simple solution to solve a very complex problem.	behavioral
You're working on a project where deadlines and targets are constantly slipping. How would you handle this?	behavioral
Why Tesla?	behavioral
Why do you want to work at Datadog?	behavioral
Give an example of an idea you advocated for and its outcome.	behavioral
Describe a time when you worked on a project that wasn't initially on the roadmap. What prompted this project, and how did you decide it was worth pursuing?	behavioral
How would you explain machine learning to a five-year-old?	behavioral
What do you look for when hiring for a team manager role?	behavioral
Describe your machine learning experience.	behavioral
Describe a situation where you implemented an idea despite facing resistance.	behavioral
Do you work well in fast-paced environments?	behavioral
Tell me about a time you had to learn something quickly.	behavioral
Tell me about a time you dealt with a difficult situation or roadblock while designing a product and how you obtained stakeholder buy-in.	behavioral
Tell me about the most ambiguous project you have owned.	behavioral
Do you have any concerns or reservations about this role?	behavioral
How do you demonstrate ownership and drive something end to end?	behavioral|execution
Tell me about a client-facing experience.	behavioral
Tell me about a time when you took on a task outside your job description.	behavioral
Tell me about a time you built/launched a product from 0 to 1.	behavioral
Tell me about a time you proposed a non-intuitive solution to a problem and how you identified that it required a different way of thinking.	behavioral
What does integrity mean to you? Describe a time you showed it.	behavioral
Tell me about a time when you launched a product.	behavioral
What is the most important metric for Instagram's verified badges?	behavioral|analytical|execution
Tell me about a product or feature you shipped.	behavioral
Looking back on your most recent project, what would you have done differently?	behavioral
Talk me through your work experience in the past year.	behavioral
What would you do if you had to deliver a product or feature in half of the initial timeline?	behavioral
Tell me about your process for working with design teams.	behavioral
How do you gather feedback from users?	behavioral
Tell me about a time when you discovered an area of opportunity that hadn't been fully explored. How did you identify it, what actions did you take, and what was the outcome?	behavioral
How have you used AI to bring about innovation and change either internally or externally to customers?	behavioral|technical
What is the difference between a product manager and a product owner?	behavioral
Tell me about your model of engaging with engineering.	behavioral
If you discovered a colleague's actions were unethical, how would you handle it?	behavioral
Tell me about a technical issue you resolved in your current role.	behavioral|technical
Tell me about a time you used automation to improve a process.	behavioral
As the owner of a supermarket, what would you do after experiencing 500% revenue growth?	behavioral|productStrategy
Tell me about a situation where you didn't reach your goal.	behavioral
Describe a situation where you managed stakeholders with conflicting priorities.	behavioral
What are the most important attributes of a Product Manager and why? Provide examples from your past experiences that demonstrate these attributes.	behavioral
What is your product ideation process?	behavioral|productStrategy
Tell me about a failed product or project.	behavioral
What are the top 3 to 4 skills a PM should have?	behavioral
Tell me about the biggest impact you've had on an organization.	behavioral
What is the value of a Google Photos user to Google?	behavioral|analytical|execution
Tell me about a challenge you faced and how you overcame it.	behavioral
Prepare a presentation about a complex project you led from start to finish.	behavioral
Describe a situation when you had conflicting responsibilities and how you managed it.	behavioral
How do you set priorities with limited resources?	behavioral|productStrategy
Walk us through a project where you used analytics.	behavioral|analytical
Why work at PayPal?	behavioral
What do you think are Airbnb's biggest risks?	behavioral
Tell me about a time you used an AI tool to help with a piece of work or study, and had to work out how to use it effectively.	behavioral|technical
Tell me about a technical debt you introduced and its consequences. What trade-off options did you have?	behavioral|technical
Tell me about a time when you failed to pitch something to leadership.	behavioral
Can you explain the Agile methodology and its key principles?	behavioral
Walk me through a technical feature you've led.	behavioral|technical
Describe a situation where you encountered a problem that no one was willing to investigate because it was considered outside their scope.	behavioral
What are your career goals?	behavioral
Tell me about a situation that required you to dig deep to find the root cause.	behavioral|analytical
Tell me about customer obsession.	behavioral
Why do you want to work at Amazon?	behavioral
What role does Nvidia play in shaping the tech industry?	behavioral
What goals would you set for DoorDash, and what would be your North Star? How would you prioritize between launching new features to increase orders or simplifying the onboarding funnel to attract new restaurants?	behavioral|analytical|execution
Tell me about a time you knew what to do and were prepared to back up your claims.	behavioral
How do you balance engineering foundational work with building new features?	behavioral|technical
Tell me about a time you provided feedback that was helpful to a peer.	behavioral
Name three software or hardware products you started using in the last three months. I will select one, and I would like you to explain how you will track user engagement with it. What factors should the company consider?	behavioral|analytical
How would you collaborate with a blind teammate?	behavioral
Tell me about a time you had to design OKRs for an organization.	behavioral
Tell me about a time you had to get alignment from other teams or stakeholders.	behavioral
What is your favorite leadership principle?	behavioral
Tell me about a time you were responsible for getting something done where quality was important.	behavioral
Tell me about a time you showed customer obsession.	behavioral
What is the goal of Airbnb hosts?	behavioral|analytical|execution
Tell me about your most impactful project.	behavioral
Why do you want to work at Adobe?	behavioral
How do you manage a team?	behavioral
What tradeoffs did you consider on products you worked on?	behavioral
Why do you want to work at Agoda?	behavioral
Tell me about a time you successfully delivered a project without a budget or resources.	behavioral
What motivates you?	behavioral
Tell me about a time when a customer came to you with a problem, but that was not the actual problem they were facing. How did you identify the root cause and realize what they were looking for was different from what they were asking for?	behavioral
How do you handle a team with diverse backgrounds?	behavioral
How do you work with both engineering teams and non-technical stakeholders?	behavioral
Tell me about a product you built that used AI or large language models at scale to solve a customer problem.	behavioral|technical
Tell me about a time when you worked on a team and demonstrated leadership.	behavioral
Describe a challenging product problem you faced and how you overcame it.	behavioral
Why do you want to join Amazon?	behavioral
Which leadership principle do you least resonate with?	behavioral
Why do you want to work at Atlassian?	behavioral
How would you determine if launching a new product is worthwhile?	behavioral|productStrategy
Tell me about your experience.	behavioral
Today is Wednesday, and you need to deliver a release on Friday that is crucial for a key customer. The engineering manager reports a major bug. What do you do?	behavioral|analytical|execution
Define your ideal workplace and colleagues.	behavioral
How did you handle stakeholder management on your past projects?	behavioral
How would you secure resources or funding for your product?	behavioral
How do you use AI in your personal life?	behavioral
Tell me about a project where you recognized the need to alter the strategy or direction.	behavioral
Why do you want to work at Rippling?	behavioral
Tell me about a time when you had to take a call without proper data and had to rely on your instincts in a restricted time environment.	behavioral
Tell me about a time when you made a poor decision, and learned from it to make a better decision after.	behavioral
Did you ever hit a major roadblock on a project, and how did you unblock the team?	behavioral|execution
What is the most technical initiative you have handled as a Product Manager?	behavioral|technical
Tell me about a time when you had to work with an engineering team to make some tradeoffs.	behavioral
Why do you want to work at Airbnb?	behavioral
What goals would you set for the Reels recommendation engine?	behavioral|analytical|execution
Have you done any “vibe coding” or built anything outside work that shows AI-first product thinking?	behavioral
Tell me about a time when you had to exert influence to drive a decision.	behavioral
Tell me about a time when you worked on something you were passionate about.	behavioral
Tell me about a time when you disagreed with your manager or peer on something important to the business.	behavioral
Why do you want to work at Scale AI?	behavioral
Tell me about a time you pushed back on leadership.	behavioral
Tell me about a time when you had two deadlines at the same time. How did you manage the situation?	behavioral
Tell me about your product management experience.	behavioral
Do you have experience managing a team?	behavioral
Tell me about your experience working with scientists.	behavioral
Tell me about a time when you were unable to launch your product on schedule.	behavioral
As the CEO of Google, should the company continue, slow down, maintain, or ramp up investments in the Pixel handset line?	behavioral|productStrategy
How do you plan your team composition?	behavioral
Why do you want to work at Walmart Labs?	behavioral
Why do you want to work at Salesforce?	behavioral
Why do you want to work at ebay?	behavioral
Tell me about your recent role.	behavioral
Tell me about a time when you had to communicate a change in direction that you anticipated people would have concerns with.	behavioral
What is a skill you have that is not listed on your resume?	behavioral
Why are you interested in working at MongoDB?	behavioral
Why work at Atlassian?	behavioral
Why do you want to join BCG X?	behavioral
What other companies are you interviewing at and why?	behavioral
How do you collaborate with developers and designers?	behavioral
Tell me about a time you explained something complicated to someone who was less familiar with the subject.	behavioral
Tell me about a time you experienced a major setback after putting significant effort into something.	behavioral
Tell me about a time when you redesigned a process and the reasoning behind it.	behavioral
Tell me about a time when you stepped up into a leadership role.	behavioral
How would you measure the success of your favorite product as the PMO?	behavioral
What is your favorite music app and why?	behavioral
Tell me about a time you got a project back on track.	behavioral
Explain prime numbers to a five-year-old.	behavioral|technical
How would you handle a disagreement with an engineer over a product decision, balancing data insights with their technical perspective while preserving collaboration?	behavioral
Tell me about a product you shipped that failed.	behavioral
Tell me about something you learned that improved your job performance.	behavioral
Tell me about a challenge you faced when working with sales.	behavioral|productStrategy
How do you expand your product management skills?	behavioral
How would you demonstrate success without concrete results to share?	behavioral
Why American Express?	behavioral
Tell me about a time when your work received criticism.	behavioral
Tell me about a time when you influenced a peer with a differing opinion.	behavioral
Tell me about a time you worked with someone whose priorities or way of working was very different from yours.	behavioral
What's your favorite type of stakeholder and why?	behavioral
Tell me about your experience in consumer product management.	behavioral
How do you write your PRDs?	behavioral
Estimate the total miles run by joggers in Central Park.	behavioral|estimation
Why do you want to be a PM? What experiences have pointed to this being the right role for you?	behavioral
You are responsible for pricing at physical Walmart stores. How would you increase revenue by decreasing prices?	behavioral|analytical
Tell me about your experience and role in your most recent team. What are you looking for in this job?	behavioral
Tell me about a time when you succeeded as a product manager.	behavioral
If engineers are not on board, how do you build rapport with them and influence them?	behavioral
Tell me about something you’ve done in product that made you very sad.	behavioral
Can you introduce yourself?	behavioral
Describe a time you went out of your way to learn something and how it helped you.	behavioral
Tell me about a time when you changed the direction of the organization through your actions.	behavioral
Your recently launched feature isn't meeting customer expectations, but your engineering team and roadmap are at capacity. How would you address this?	behavioral
How have you built trust with your team and cross-functional stakeholders during significant strategy shifts?	behavioral
Why do you want to work at Uber?	behavioral
What do you find to be the most challenging part of being a Product Manager?	behavioral
Tell me about a time when you convinced your co-worker to adopt your approach. What was the outcome?	behavioral
Tell me about your e-commerce experience.	behavioral
What challenge do you anticipate in this role, and what excites you most about it?	behavioral
What changes or improvements would you recommend to the company's WFH policies to increase employee productivity and satisfaction?	behavioral
Tell me about a time your roadmap changed and why.	behavioral|execution
Tell me about a time when you encountered obstacles in your plan. How did you address them?	behavioral
Why do you want to work at Glean?	behavioral
Do you like to look up data? Do you prefer data-driven decision making over intuition?	behavioral
Tell me about a time you dove deep.	behavioral
You have a new capability that's extremely powerful but potentially risky, how do you decide whether or not to ship it?	behavioral
Have you directly spoken with customers or managed customer relationships yourself?	behavioral
Assuming AR-enabled glasses exist in 2031, how many do you think will ship that year? What factors will you consider in your estimation?	behavioral|estimation
What products have you worked on that you launched or scaled?	behavioral|technical
What do you think are the key deliverables of a product manager?	behavioral
You are a PM at Cisco facing supply chain issues. Role play a conversation with your client on how to address this.	behavioral|execution
You're the CEO or VP of your favorite product. How would you structure your organization and why?	behavioral|productStrategy
Describe a time when an experiment you conducted yielded unexpected results. How did you react to the outcome?	behavioral
What are three consumer apps you use regularly and why?	behavioral
What aspects do you like about product management and what aspects do you not like?	behavioral
How do you operate in a matrix organization?	behavioral
How do you handle it when you are the bottleneck for engineering?	behavioral
How did you influence a team that didn’t report to you?	behavioral
If a stakeholder or customer gives you a requirement, how would you approach it?	behavioral
Tell me about a time you had to cut scope to ship faster.	behavioral|execution
Tell me about a time you hired or worked with people smarter than you.	behavioral
If you could float on water, like a boat, what would you be and why?	behavioral
How would you approach your stakeholders if you cannot deliver the feature in the next six months?	behavioral
Tell me about your most significant accomplishment. Why was it significant?	behavioral
Tell me about a time when you were surprised during your work as a data product manager.	behavioral
An amusement park has a ride with a long queue that is a growing concern. How would you address this issue?	behavioral|analytical
When managing a budget, what are some ways you get more out of less?	behavioral
How would you track success at Slack?	behavioral
How do you approach building prototypes using AI tools versus traditional coding?	behavioral
Tell me about a time when you had to design an A/B experiment.	behavioral|analytical
What do you hate about product management?	behavioral
Tell me about a time you had to deal with scope creep.	behavioral
Why do you want to work at Headway?	behavioral
Tell me about a time when you felt the most challenged.	behavioral|analytical|execution
How would you react to finding the price of a product in a drug store to be very high?	behavioral
You're leading a geographically dispersed team. What strategies and practices would you implement to ensure clear and effective communication?	behavioral
How do you interact with product marketing during a product lifecycle?	behavioral
What should America do about TikTok?	behavioral
You suggest changing Uber’s driver incentives, but data shows it might hurt supply. How would you proceed?	behavioral
Tell me about a feature you shipped and how you influenced its priority.	behavioral
What is your process for crafting effective user stories? What practices have you found beneficial?	behavioral|analytical|execution
Have you ever faced a project deadline that was earlier than expected? How did you handle it and what was the outcome?	behavioral
How many people are flying to and from SFO in a day?	behavioral|estimation
Why do you want to work at LinkedIn?	behavioral
If you were to eliminate one USD bill, which would it be and why?	behavioral|productStrategy
Tell us about a time when you received feedback that helped you improve.	behavioral
Why do you want to work at DocuSign?	behavioral
How do you build relationships?	behavioral
Tell me about your experience working with Agile, specfically with Kanban	behavioral
Why do you want to work at Lyft?	behavioral
How would you describe the culture of the teams you have worked on?	behavioral
As a Home Page PM at Netflix, how would you measure the success of your product?	behavioral|analytical
You're the PM of a non-profit food bank. You've just received a large charitable donation. How do you prioritize where to use the money?	behavioral|productStrategy
What areas would you like to personally improve as a Product Manager?	behavioral
What products have you built or influenced most strongly?	behavioral
What is your philosophy of Product Management?	behavioral
What would you do on your first day as a PM?	behavioral
Tell me about a system you are currently working on.	behavioral
Why do you want to work at Discord?	behavioral
How did COVID-19 affect Uber?	behavioral
Where do you see your career going in the next few years?	behavioral
Tell me about something you're passionate about.	behavioral
Take a technical project you worked on and explain it to a product marketing manager.	behavioral
How do you find the business value from an ambiguous question?	behavioral|analytical
Should Google provide Google Home devices to hotel room guests?	behavioral|productStrategy
Tell me about a time when you decided between customer-centric and business-centric goals.	behavioral
Tell me about a time when you had to ask more questions or dig deeper to get to the bottom of something.	behavioral
Have you tried PowerPoint and what would you improve about it?	behavioral
Design a product to help flightless birds navigate a big city.	behavioral
Tell me about a time you shipped an AI powered product.	behavioral|technical
Why work at Slack?	behavioral
Tell me about a time when you worked with limited information to drive customer outcomes.	behavioral|productStrategy
Tell me about a tough product decision you made and how you backed it up.	behavioral
Tell me about a time you struggled on a project.	behavioral
How would you convince engineering to go down a certain path?	behavioral
How do you spend your day at work?	behavioral
Who is your best employee or resource, and what makes them the best?	behavioral
How have you worked on quick iterations with UX designers in the past?	behavioral
What is an idea you have used in your career to add value to an organization?	behavioral
Which of Twilio’s values appeals to you the most?	behavioral
Why do you want to work at Perplexity?	behavioral
Tell me about a time when you created a product or feature without the client requesting it.	behavioral
What got you interested in technology?	behavioral
What product are you most proud of? What problems did you solve and what were the outcomes?	behavioral
Who is your role model?	behavioral
How do you define the PM job, and which part of it interests you?	behavioral
You are tasked to launch a RFI (Request for Information) Tool. How would you plan to develop and launch this product?	behavioral|productStrategy
What is your pet peeve?	behavioral
Why do you want to work at Twilio?	behavioral
You are a PM at Amazon deciding on entering the smartphone market. How would you proceed to make a decision before the senior management meeting?	behavioral|productStrategy
How have you worked with designers to A/B test different iterations?	behavioral
What was the most difficult episode in your work, and how did you overcome it?	behavioral
What's an area you're trying to improve?	behavioral
How open are you to critical feedback? Tell me about any critical feedback you've received from past experience.	behavioral
Tell me what you know about Hubspot and its market share.	behavioral
What kind of news do you read?	behavioral
What experience or work have you done with prosumers in the past?	behavioral|technical
As a Product Manager, how would you measure the success of Toshiba's self-checkout systems used by millions of grocery store shoppers daily?	behavioral|analytical|execution
What motivates you to get up from the bed?	behavioral
What technical knowledge do you have that would make you successful in this role?	behavioral
Tell me about a time when your technical knowledge helped the team make a decision.	behavioral
If I spoke to your previous supervisor, how would they describe you?	behavioral
Describe a time when you brought two departments together to work more effectively.	behavioral
Why did Yelp sell Eat24?	behavioral
How can Facebook improve preparing for another pandemic?	behavioral
What’s your favorite project that you have worked on?	behavioral
As a PM, how do you work with users?	behavioral
What are your core product principles?	behavioral
What 3D or foundational physics experience do you have from your previous roles?	behavioral
Tell me about your academic background.	behavioral
Why do you want to work at Twitter?	behavioral
What have you learned from your experience as a founder that would make you a good product manager?	behavioral|analytical
Tell me about a time when you were more proactive than others.	behavioral
How would you explain cricket to someone who has never encountered the sport?	behavioral
Describe a situation where you learned something from media and successfully applied it to your work.	behavioral
Tell me about a time when you undertook an entrepreneurial endeavor in a personal or professional setting.	behavioral
Why do you want to work at Shure?	behavioral
Have you ever worked with an external subject matter expert? How did you approach it?	behavioral
Explain why Airbnb is a good app.	behavioral
Why do you want to work at Oculus?	behavioral
Tell me about a non-obvious insight that you had that drove business impact.	behavioral
Discuss version control on Google Docs.	behavioral
What do you do in your free time?	behavioral
Tell me about a time you had to change the strategy of a product.	behavioral|productStrategy
You own an internal AI platform that other teams build agents on. What's your strategy, and if you could only own one metric, what would it be?	productStrategy|analytical|technical
How would you grow seat expansion at Notion?	productStrategy|analytical
How do you approach GenAI safety in consumer products?	productStrategy|technical
You're a PM at Meta. Why should Meta continue investing in Reels? What goals and metrics would you set?	productStrategy|analytical
You're a PM for Spotify. How would you increase revenue 5x in the next five years?	productStrategy
You're a PM launching payments in third world country. How would you drive adoption?	productStrategy
How would you 10x Duolingo?	productStrategy
How would you convince leadership to build a wristwatch for the elderly?	productStrategy
As a PM at Meta, how would you make users feel less guilty about using Instagram while also increasing revenue?	productStrategy
Propose solutions to optimize the speed of hiring developers at Revolut.	productStrategy|analytical
Should Google enter the furniture market?	productStrategy
What's the biggest threat to YouTube?	productStrategy
You're a PM at Revolut. How would you improve our referral program over the next 3 months?	productStrategy
You're a PM at Google. How would you sunset Gmail?	productStrategy
You're a PM at Google. Which product would you choose to work on?	productStrategy
How would you expand Capital One Shopping?	productStrategy
Imagine you’re the chief product officer of Zoom and you’re facing a lot of competition from Teams and others. What would you do?	productStrategy|analytical
Tell me about a product you launched successfully.	productStrategy
You're a PM at Spotify considering adding a feature for artists to go live. Should you invest in this?	productStrategy|analytical
You're a PM at Meta. Explain why the company created Meta Pay. How would you set goals and measure the success of this product?	productStrategy
How would you improve our hiring conversion and time to hire from application to offer rollout?	productStrategy
If the adoption of an AI product is low, how would you fix it?	productStrategy|execution
As a PM for Instagram Shops, how would you increase the number of transactions?	productStrategy|analytical|execution
Recommend a growth strategy for Capital One shopping.	productStrategy
How would you improve the revenue of our payments product?	productStrategy|analytical
Why is Android strategic for Google?	productStrategy
Should Google enter into the online furniture-selling market?	productStrategy
How would you launch a product for the proactivity space in Gemini?	productStrategy|technical
You're a PM at Ticketmaster. How would you identify and solve the biggest problem in the post-booking experience?	productStrategy|analytical
How would you 3x the revenue for Trip Advisor?	productStrategy|analytical
You're the PM of Revolut's trading platform. Profits have declined to negative for the first time. How would you investigate this issue?	productStrategy|analytical
How would you disrupt the film industry using YouTube?	productStrategy
You're a PM at Netflix. Should Netflix launch a podcasting app?	productStrategy
As a YouTube PM, how would you evaluate the suggestion to develop a tool for content creators to generate ideas with scripts automatically?	productStrategy|analytical
How would you launch a new ChatGPT model.	productStrategy|execution
As a PM for Zepto, how would you develop a strategy to increase the average order value per user?	productStrategy
What value do virtual card numbers bring to Capital One?	productStrategy
You're the PM for one of your favorite products. What is your strategy for the next year?	productStrategy
How should Google respond to the Claude desktop app?	productStrategy
You're a PM for Max, HBO's video streaming service. Roku wants to include an HBO button on their new remote control. How much should HBO pay for this feature?	productStrategy
What strategic reasons might Meta have for building Meta Pay? What objectives should Meta set for Meta Pay? What metrics would you use to measure its success?	productStrategy|analytical
You're a PM at a top-up team. How would you launch cash deposits? If one of the main KPIs is down, how would you go about addressing it?	productStrategy|analytical|execution
You're a PM for Meta's Payments Platform. How would you improve the platform and what north star metric would you use?	productStrategy|analytical
You're a PM for Google Search. How would you grow this product?	productStrategy
We're considering introducing a new ads placement on our app's homepage. Should we do it?	productStrategy|analytical
Should Google enter the grocery market and how?	productStrategy|analytical
Grow new Airbnb users by 3x.	productStrategy
How would you approach creating a product roadmap without prior knowledge of the product?	productStrategy
You're a PM for a chat messenger app. How would you prioritize between adding emoticons on the chat or adding chat backup?	productStrategy|analytical
You're a PM for a ride-sharing app. How would you enhance customer experience and reduce ride cancellations?	productStrategy
How would you price Amazon Prime?	productStrategy
If you had unlimited resources at Google, what would you build and why?	productStrategy|technical
How would you reduce financial crime complaints by 30% in three months?	productStrategy|analytical|execution
If you had $1 billion, what would you build using generative AI?	productStrategy
How does Capital One Shopping create value for Capital One?	productStrategy
You're a leader at Google and they've built a bridge from Africa to the United States. What should Google do next?	productStrategy
How would you explain the value of Capital One Shopping to a new business stakeholder at Capital One?	productStrategy
A leading Canadian grocery chain is considering opening its first store in Montreal. Should they? If yes, what should be the ratio of self-checkout kiosks to cashier counters?	productStrategy|estimation
You have a technology that translates speech/text to animal language. How do you take this to market?	productStrategy|technical
What is the value of moving all Capital One customers to use the mobile app?	productStrategy
As a PM at Airbnb, how would you increase bookings?	productStrategy
As a PM for a gaming console, why would you decide to build the next-generation console, and how would you measure its success?	productStrategy|analytical
Should LinkedIn acquire Discord? Why or why not?	productStrategy
You're a PM for Walmart building a new fulfillment center. What products would you stock?	productStrategy
Why should Meta invest in noise-cancelling headphones, and what goals would you set for this product?	productStrategy|analytical
You're a PM for JP Morgan Chase. Define OKRs, strategy, and goals for a new DevSecOps platform.	productStrategy
What should LinkedIn build next?	productStrategy
You're a PM at Netflix tasked with launching their first ads program. How would you approach this?	productStrategy
If Google Maps wants to launch in South Korea, how should it choose between three local vendors for map data?	productStrategy
How would you grow the virtual card number feature?	productStrategy
You're a PM for Facebook Events. Why would Meta build this product and what metrics would you use to measure its success?	productStrategy|analytical
Discuss a strategy to expand Meta's presence in the Virtual Reality market.	productStrategy
How would you improve the customer satisfaction rating (CSAT) for Costco, a membership-only retail store?	productStrategy
You're PM for Facebook ads. How would you define success metrics for the team? You're considering adding GenAI capabilities to the ad creation process for new sellers. How would you decide whether to ship this?	productStrategy|analytical
Should Agoda launch a subscription service called 'Agoda Prime'?	productStrategy
To make the Pixel the best smartphone on the market, what are the main areas (top 3) you would prioritize?	productStrategy
How would you grow Microsoft Copilot by 10x?	productStrategy
How would you prioritize solving the worst post booking experience for Google flights?	productStrategy
How do you develop your product strategy and roadmap?	productStrategy
What milestones would you look for to determine if a product isn’t performing well, and what process would you lay out to sunset the product while handling stakeholders?	productStrategy|analytical|execution
How would you solve traffic congestion in Seattle?	productStrategy|analytical
You're the GM of Google Photos preparing a one-page document. What key metrics would you include?	productStrategy|analytical
Develop a strategy for OpenAI's fine-tuning capabilities using publicly available docs.	productStrategy|technical
Imagine you launched a feature that users really like and find helpful, but it isn’t driving any measurable business value. What would you do?	productStrategy
Imagine that Open AI has recently built a home pod type device with ChatGPT for public spaces like hotels, offices, restaurants. The prototype is done and ready to launch. You're the PM for home pods, what goals would you set?	productStrategy|analytical
Should Microsoft Azure build a data center in space?	productStrategy
You're a PM at Google. How would you sunset YouTube?	productStrategy
How would you pitch a new database product to a venture capital firm specializing in databases and analytics?	productStrategy
How would you prioritize between fixing a bug or shipping a new feature?	productStrategy
If you were the PM for proactivity on Gemini, how would you figure out the strategy and path forward?	productStrategy|analytical
You have 3 years to make X the best in the world. What strategy would you implement?	productStrategy
You were hired by an airline consortium to improve the perception of air travel. What would you do with a budget of $10M in one year?	productStrategy|analytical|execution
What should be Youtube's growth model for the next 10 years?	productStrategy
You're a PM for Google. How would you recruit tutors for a new Google online tutoring service?	productStrategy
How would you develop a strategy to acquire more users for Uber?	productStrategy
Considering that 60% of visitors view the store's return policy page on Shopify-powered sites, how would you assist merchants to be more successful as a PM at Shopify?	productStrategy|analytical
How would you increase Amazon Prime's revenue by 20%?	productStrategy
Design an online ticketing platform to compete with Ticketmaster.	productStrategy
As the PM at Airbnb, how would you enhance the discovery of listings over the next six months?	productStrategy
How would you decide which features to build and not build?	productStrategy|analytical
Google has just launched a new generational elevator. How would you convince customers to buy the product?	productStrategy
How would you prioritize features on TikTok to improve, and how would you approach improving the features you've identified?	productStrategy
Should Agoda make the stay free for users who write reviews for new hotels?	productStrategy|analytical
As a leader at Spotify, how would you triple its revenue in the next three years?	productStrategy
How would you build an ad platform for Robinhood?	productStrategy
How do you 2x Amazon's cart value in 6 months?	productStrategy|analytical
Why did Sears fail?	productStrategy
How would you monetize Google Assistant?	productStrategy|technical
If Meta Pay did not exist, would you recommend that Meta develop its own payment solution internally or seek a partnership? Justify your decision.	productStrategy
You're a PM at Spotify. How would you approach increasing the price of the service?	productStrategy
You're a PM at a SaaS startup. What are the key requirements for integrating with Google Cloud Marketplace?	productStrategy|technical
You're a PM at Uber. There's a growing issue of drivers encouraging riders to pay cash instead of using the Uber mobile app. How would you address this issue?	productStrategy
Pick a product of your choice. What are its goals, and what’s in your monthly business review deck for the leadership team?	productStrategy|analytical|execution
What are the business benefits and strategic reasons for a bank to develop a banking app?	productStrategy
Should Microsoft change its pricing models?	productStrategy
Engineers are complaining that the simulation for training autonomous vehicles is not realistic enough. What would you do as a PM?	productStrategy
As a leader at Target, how would you increase revenue?	productStrategy
How would you increase revenue for a UPI product (Unified Payments Interface), an Indian instant payment system?	productStrategy
Is introducing Meta AI within Instagram DMs a good investment for Meta? If so, why? What are the goals you would set? What metrics would you track to see if it is working and to ensure product health?	productStrategy|analytical
How would you improve user engagement on Netflix?	productStrategy|analytical
Square recently launched a product that helps sellers train their staff. What is your strategy for increasing the revenue of this product by 5x in the next year?	productStrategy
You are PM for Instagram. How would you decide on investing in a verification badge?	productStrategy|technical
How would you increase sales of Google's wireless headset?	productStrategy
Why did Google build Chrome?	productStrategy
How would you grow Google Pixel buds?	productStrategy
Design price alert notifications for the Coinbase app.	productStrategy|analytical|execution
What strategic pillars will you use to keep Maps data fresh through user-generated content?	productStrategy
Why should Meta build Facebook Events, and what metrics would you use to measure success?	productStrategy|analytical
How would you convince Facebook-only users to also use Instagram?	productStrategy
Increase the profit per user of a product of your choosing.	productStrategy|analytical
How would you 10x Google Cloud IoT?	productStrategy
Who are TikTok's competitors?	productStrategy
You're a growth PM for Chrome Browser. Design a 3-year strategy for the browser.	productStrategy
Imagine you are a PM at Amazon. How would you solve a high return rate on Amazon orders?	productStrategy|execution
As a PM and product thinker, how do you use AI?	productStrategy|technical
Users are creating more Instagram Stories, but engagement is down. What metrics would you track to improve this?	productStrategy
How do you build an effective product-led growth strategy?	productStrategy
If you could only talk to one customer of your product, who would you pick to learn feedback from and why?	productStrategy
You are a PM at Uber. Which market should Uber expand into next?	productStrategy
How should Adobe Creative Cloud target small businesses in Singapore?	productStrategy
What technical components are needed to implement spending limits for virtual debit cards?	productStrategy
You're a PM for Google News. What would be your product strategy for the upcoming year?	productStrategy
You're a financial security product PM. How would you use AI to enhance security across banking systems?	productStrategy|technical
You are working for a retail company that wants to improve user engagement on a telemedicine platform by leveraging their retail data. What is your approach?	productStrategy|analytical|execution
If WhatsApp becomes the default OS communication layer, how should Android respond?	productStrategy
How would you launch a product for a digital library as a Google PM?	productStrategy|analytical|execution
How would you increase engagement for Google Maps?	productStrategy
You are a PM at Intuit. Increase the adoption rate for quickbooks.	productStrategy
You are a PM at Audible. How would you 3x audible's revenue in 1 year?	productStrategy|analytical
You are a PM at Amazon and want to increase the NPS. What would you do?	productStrategy
Imagine you are a PM at Amazon and Walmart is entering your country. How would you respond?	productStrategy
Should Facebook remove the mandatory profile picture upload during initial setup?	productStrategy|analytical|execution
How would you improve Apple Music?	productStrategy
Describe a SaaS pricing and packaging strategy project you managed, detailing the objectives, challenges, methodology, data and tools used, and outcomes.	productStrategy|analytical
How would you implement safety features for Roblox's private messaging between players?	productStrategy
What would be your strategy to improve Google Maps as a product?	productStrategy
You're the first product manager at a new startup that has invented teleportation, currently working between two small rooms. What would you do first?	productStrategy
A key metric is declining—what would you investigate first and how would you prioritize what to build?	productStrategy
As a product manager ready for launch, what is a good go-to-market strategy?	productStrategy
Define a 10-year roadmap for Google Maps.	productStrategy
How would you increase revenue and market share for Skype?	productStrategy
As a VC offering you $20M to build any technology-enabled product/service, how would you get started?	productStrategy
How do you drive adoption for a new product?	productStrategy
You're a PM at WhatsApp tasked with increasing user engagement. What features will you build and how will you prioritize and evaluate them?	productStrategy|analytical|execution
How would you leverage discovery features like search to acquire users for TikTok Shop?	productStrategy
You're a PM for Gmail. Design a three-year product roadmap.	productStrategy
You're the Head of Product at Spotify. What goals and strategies would you set?	productStrategy
Google TV is a hardware product and tech reviewers love it. However, out of 1,000 customers, 40% are 1-star reviews and 40% are 5-star reviews. What would you do?	productStrategy
Should Uber enter the e-scooter space in SFO, given a timeline from 7-8 years ago?	productStrategy
If there was another team building something that directly competed with your product, what would you do?	productStrategy|analytical
You're a PM at Instacart responsible for growing the Business Customers segment. What strategies would you implement to attract and retain businesses such as restaurants, retailers, and offices?	productStrategy
How would Google enter the food delivery space?	productStrategy|technical
Choosing a mobile app, how would you increase user engagement by 100x?	productStrategy
You're a PM for a payment gateway with a $10 million extra budget for the next 1-1.5 years. Where would you invest it?	productStrategy
How do you balance shipping a product against investing time in a platform?	productStrategy|execution
How would you increase profits for enterprise customers on your data platform?	productStrategy|analytical
What goals do you have for Facebook Marketplace?	productStrategy|analytical|execution
You're a PM at Nvidia. How would you keep Nvidia's product lineup competitive?	productStrategy
You're a leader at DoorDash. What should DoorDash build next?	productStrategy
What metrics would you use to evaluate the success of Meta Pay?	productStrategy|analytical
As the CPO of ChatGPT, what will your strategy for the next 2 years be?	productStrategy
Walmart's top product, dishwashing liquid, drives strong sales. Now eyeing the laptop market, would you invest in boosting dish soap production or launching a new laptop line?	productStrategy
Estimate the monthly profit per user for Capital One shopping.	productStrategy|estimation
You're a PM on the Google Pixel team. What would justify launching an affordable entry-level Pixel phone?	productStrategy
How would you increase Spotify Premium subscribers?	productStrategy
What is the current strategy of 15-minute delivery apps?	productStrategy
If there is one Google product you would sunset, what would it be and why?	productStrategy
How could e-commerce platforms enhance the shopping experience to be more inspirational?	productStrategy
Choose a product and tell me how you would prioritize new features for it.	productStrategy
How do you launch a product?	productStrategy|analytical|execution
How would you determine the need for a platform?	productStrategy
What are the biggest trends you see in the security industry?	productStrategy
Should Slack enter the education market by launching Slack for education?	productStrategy
How would you price the Amazon Kindle at launch?	productStrategy|technical
What are Netflix's risks if they expanded to China?	productStrategy
As the PM responsible for the ride experience at Lyft, what would be the most effective solution to address the major issues occurring after the driver-rider match process?	productStrategy
Based on the latest AI news, what ideas do you have that are one step beyond what exists today?	productStrategy
What type of travel product would you build for Facebook?	productStrategy
Why did Microsoft buy LinkedIn?	productStrategy
How would you launch a simulation tool in a new locale?	productStrategy
How do you think TikTok should monetize?	productStrategy
Should Capital One continue to invest in developing markets?	productStrategy
You are launching an autonomous vehicle service in Austin. Estimate market size, demand, and optimal fleet size, plan for peak and off-peak periods, and explore business strategy options such as operating the fleet or licensing technology.	productStrategy|estimation
As a product manager for Uber Eats, what goals do you set?	productStrategy|analytical|execution
You're a PM at AllTrails. How would you improve its retention rates, including for its premium subscription service?	productStrategy|analytical
How can we prevent users under 18 years old from lying about their age during signup?	productStrategy
How do you decide between building a solution in-house or buying an existing one?	productStrategy
Should Google offer an Airbnb competitor?	productStrategy
How would you triple the revenue of Google Photos?	productStrategy
How would you increase sales of the Pixel?	productStrategy
How would you triple the revenue of Craigslist over the next 5 years?	productStrategy
How would you increase the conversion rate for YouTube Premium?	productStrategy
Why did Microsoft buy GitHub?	productStrategy
How would you protect Roblox's intellectual property, such as 3D objects, character skins, or accessories?	productStrategy
How would you prepare a presentation for the CEO, within two weeks, on Microsoft Shifts’ current performance and potential improvements?	productStrategy
As a PM for an automotive company interested in exploring the generative AI space, how would you evaluate whether this technology is suitable and beneficial for the business?	productStrategy
You're on the Reddit video team. How would you work with the Feeds team to rank videos higher?	productStrategy
How would you increase the Average Order Value (AOV) for Swiggy?	productStrategy
As a PM for Anthropic, how would you increase token usage on Claude?	productStrategy|analytical
How would you evaluate the idea of OpenTable offering reservations for desks and offices?	productStrategy
How would you position Cosmos?	productStrategy|technical
What would change if internet speed were 100 times faster than today?	productStrategy|technical
On your first day as a Google PM, how would you increase Google Home sales by 10X?	productStrategy
Should Google invest in developing a capability to assess WiFi quality in various locations? If so, how would you approach building it?	productStrategy
You're a PM for Google Chrome on large screens. Build the three-year innovation roadmap.	productStrategy
How would you eliminate demand on self-help chatbot?	productStrategy|analytical
Why is it important for users to complete their LinkedIn profile? Discuss both user and enterprise perspectives.	productStrategy
Help Spotify launch in South Africa.	productStrategy
How would you balance product velocity with safety constraints for a very powerful but risky new capability?	productStrategy
Where do you see the 15-minute delivery app in the next five years?	productStrategy
How would you improve supply on Zomato?	productStrategy|execution
What industry do you think could benefit the most from enterprise ChatGPT?	productStrategy
Should Google enter the Metaverse space? If so, how?	productStrategy
What should Google cloud do for the pharmaceutical industry?	productStrategy
Should Google create a Slack competitor?	productStrategy
You are PM in Meta, What is the goal for Facebook Pay in next 6months or 1 years? How would you think about tacking?	productStrategy|analytical|execution
Google wants to enter the grocery business. Mr. Sundar Pichai, the CEO, asks for your product design and strategy for this venture over the next 6-9 months. What is your plan?	productStrategy
As a PM at Amazon, how would you decide if the company should enter the smartphone market?	productStrategy
How would you create a business around autonomous vehicles?	productStrategy|execution
You work at Swiggy (3-sided marketplace - consumer, rider, restaurant). How would you create a tool to enable restaurants to create and fund their own promotional offers (% discounts, etc.) on Swiggy?	productStrategy
For Amazon Video Service, would you recommend keeping or removing the offering?	productStrategy|technical
How would you rollout a new feature for Perplexity?	productStrategy|technical
Uber is launching autonomous vehicles alongside human-driven cars. How would you decide whether to launch, and what would your success metrics be?	productStrategy|analytical
What are the company's pain points of your favorite product?	productStrategy
As a Product Manager for a calendar application working on better error handling, how would you prepare this user story for the backlog? 'As a user, I want to see when my changes haven't been synchronized recently so that I know there was a problem.' What would you change?	productStrategy
How would you 4x adoption of Uber Grocery?	productStrategy|analytical
What would you build and why? Run through an end-to-end “moonshot”-style example.	productStrategy
How would you compare Disney+ to Hulu?	productStrategy|analytical
You have a subscriber paying for YouTube TV but not using the platform, and they own a smart fridge, a Chromecast, and Google Nest. How would you increase their engagement?	productStrategy
What is the impact of AI search?	productStrategy
What role should NotebookLM play within the broader Gemini suite?	productStrategy
As Google, how would you disrupt the movie industry?	productStrategy
Lyft wants to invest in vertical take-off vehicles that can fit up to 4 people. How should we approach the market, who should be our target audience, and what features should we prioritize in our product?	productStrategy
How should Yelp expand into Asia?	productStrategy
Can you outline a framework for a go/no-go decision? For example, you are a PM who just onboarded and need to decide whether to ship a feature that the previous PM worked on.	productStrategy|analytical
You're the PM of a stock trading app like Fidelity or Zerodha. To increase the number of customers who complete their first trade after installing the app, what two new features would you launch?	productStrategy
You're a PM at a travel booking platform. Which step of the booking process would you address first to reduce drop-offs?	productStrategy
How would you price buying a season of a show on YouTube?	productStrategy
Why does Google Maps exist? What are its opportunities and threats?	productStrategy
Does Wayfair need reviews? If so, how would you build it?	productStrategy
Design a product strategy for Netflix for FY23-24.	productStrategy|technical
Should LinkedIn develop live video features?	productStrategy
Can you provide an example of a strategy you developed to address a technology gap at your company, and explain how you decided between build, buy, or partnership?	productStrategy|technical
How would Uber expand into the bicycle market?	productStrategy
Why did Google acquire YouTube?	productStrategy
How would you increase adoption of Office for web, considering its limitations compared to the desktop version?	productStrategy
Where do you think the “data world” is going—what’s coming next?	productStrategy
Design a product roadmap for Flipkart's Seller Hub mobile app.	productStrategy
Your company excels in display technology, while a dominant market player, like Qualcomm, excels in System on Chip. How would you convince this major player to purchase your product?	productStrategy
Explain how you took or would take a product from ideation to launch.	productStrategy|analytical|execution
Assuming a third-party company can detect smells, how would you assess the market opportunity and which segment would you target?	productStrategy
You're a PO at WhatsApp and have been asked to increase engagement. What would you do?	productStrategy|analytical|execution
Should Uber Eats be a separate app from Uber Rides?	productStrategy|analytical|execution
What competitive advantage does LinkedIn gain from users completing their profiles?	productStrategy
How would you market Github's Copilot inline citation feature?	productStrategy
Why do Netflix users activated by watching series have low retention rates, and what solutions do you propose?	productStrategy
How would Gemini win market share from ChatGPT?	productStrategy
How should Gemini differentiate and position themselves relative to competitors?	productStrategy
What do you think the biggest headwinds and challenges with shipping AI smart glasses will be?	productStrategy
What is your favorite health app and how would you grow it?	productStrategy
How would Notion expand into Europe?	productStrategy
As a PM at Zomato, how would you decide if Zomato should integrate with Amazon Alexa?	productStrategy
Why did WeWork fail?	productStrategy
You're a PM at a pharma company; your product helps cows produce 20% more milk, lasting a month. What pricing strategy and price would you set for the product?	productStrategy|estimation
How would you increase the frequency of user sessions on YouTube?	productStrategy
Do you think Google should launch a driverless car service for children under 16 years old?	productStrategy
How would you launch Amazon in Nigeria?	productStrategy
How does the US-China trade war affect Apple?	productStrategy
Help Deliveroo expand into the US.	productStrategy
Imagine the providers of Google Glass reduced the production cost to $10; what actions would you take?	productStrategy
Should Google maintain both Chrome OS and Android OS?	productStrategy
How would you re-architect WordPerfect as a PM to increase its market share?	productStrategy|technical
How would Snapchat expand into Indonesia?	productStrategy
What pre-work do you need to do for Google to enter a new bicycle business targeting children?	productStrategy
What do you know about data annotation and collecting data for LLM training?	productStrategy
Define a 1-year roadmap for WhatsApp in India.	productStrategy
What do you think are the biggest opportunities or challenges in the acquisition marketing space?	productStrategy
How do we increase revenue (based on favorite product)?	productStrategy
What factors do you consider when trying to integrate two different products or platforms?	productStrategy
Why did Amazon start with books first?	productStrategy
How would you approach the process of decommissioning a service or system?	productStrategy|execution|technical
1. Cost for a new Facebook customer acquisition. 2. How would you do a database migration? 3. How would you improve the LinkedIn home page?	productStrategy
As a PM for Jio Mart, how would you pilot drone delivery?	productStrategy|execution
As a PM at Reddit, how would you develop a strategy to monetize end consumers?	productStrategy
As a PM at Uber in 2015, how would you decide whether to implement cash payments?	productStrategy
How would you grow WeRize's agent network from 5,000 to 50,000?	productStrategy
Which vertical should Facebook go into next?	productStrategy
Where do you think Stitch can add value for banks?	productStrategy
You have two high-ranking VIP customers who request different features. What do you do, and which features do you build?	productStrategy|analytical|execution
Design a cereal dispenser.	productStrategy
You're launching Google Maps in Argentina vs. Brazil. How would you decide between the two markets?	productStrategy
Redesign a TV remote control.	productStrategy
If a company’s top product is dish soap but it plans to launch laptops, how would you decide where to allocate resources?	productStrategy
Which do you think was Facebook's best acquisition?	productStrategy
Why did Facebook build the Portal?	productStrategy
What can we do with internet speeds in the terabytes in the future?	productStrategy
Design a roadmap for adding or integrating purchase requests to an existing invoice management system.	productStrategy|technical
How would you launch a new product in the blue-collar service industry?	productStrategy
What would you do if the timelines of a product are scattered?	productStrategy|analytical|execution
How did COVID-19 affect HelloFresh?	productStrategy
Create a product strategy to displace MS Teams with Slack.	productStrategy
Google wants to launch a coding language. How should it go about it?	productStrategy
You've just joined a company as a PM. How would you first identify problems to work on?	productStrategy
Assess a project's competitors.	productStrategy
Explain how the US-China trade debacle impacts Apple.	productStrategy
Where should the company launch next?	productStrategy|analytical|execution
How would you monetize the Quitsure app?	productStrategy
Help RealSelf expand into South Korea.	productStrategy
How would Hoop expand into South America?	productStrategy
How would you measure success for Facebook Events?	analytical|execution
You've just launched Facebook Jobs, a marketplace for employees and employers. Job listings are up 20%, but employer response time for applicants is down 20%. How would you approach this?	analytical|execution
What are the most important metrics for DoorDash?	analytical
How would you determine success for Instagram Reels?	analytical|execution
What goals would you set as PM for Facebook marketplaces?	analytical|execution
You're a PM for Instagram Stories considering to increase the expiration time. What metrics would you examine?	analytical|execution
How would you measure the success of Facebook dating?	analytical|execution
What key metrics would you use to measure the success of Zoom?	analytical
You realized that Monthly Active Users (MAU) are down for this month. What would you do?	analytical|execution
You're the PM for a calendar app. How would you design metrics for it?	analytical|execution
You're the PM for our stock trading product. With gross profit dropping significantly over the last month, what would you do?	analytical|execution
As the Product Manager for Google Docs, facing a 10% decrease in the 'Open' metrics, what steps would you take to investigate and address this decline?	analytical|execution
How would you define success metrics for an AI-oriented feature or product?	analytical|technical
You are the PM of Messenger and notice a significant drop in DAU. How would you investigate the cause?	analytical|execution
What metrics would you focus on as the PM for YouTube?	analytical
What metrics do you use to measure the success of a product launch?	analytical
How would you execute the change of moving the 'like' button in photos to a menu under three dots on the picture?	analytical|execution
You're a PM for Reels at Meta. With Reels watch time up 20% but Instagram posts down 20%, what would you do?	analytical|execution
How many elevators are required in a building with 100 floors?	analytical
As the PM at Netflix, after launching Netflix Podcasts 6 months ago, how do you define and measure the success of this initiative?	analytical
As a PM for Meta, how would you measure the success of launching a job marketplace?	analytical
What are the key metrics you would use to measure the success of Google Sheets?	analytical
What should Airbnb's key north star metrics be?	analytical
You're a PM for Meta's Verified Badge. Why would Meta build this product and how would you set goals and success metrics for it?	analytical|execution
If you could choose 5 metrics for TikTok's customer service platform, what would they be?	analytical|execution
You're a PM at Meta. How would you measure the success of Instagram Live?	analytical|execution
How would you set a goal for Facebook reactions and measure it?	analytical|execution
You're a PM at Instagram Reels. How would you measure the success of introducing ads?	analytical
What metrics would you define for the success of Facebook Lite?	analytical|execution
You're a PM at Meta. How would you measure the success of Facebook's notification bell and its drop-down menu?	analytical
How would you enhance the experience for Airbnb users after a negative booking?	analytical|execution
YouTube comments have increased, but watch time has decreased. What actions would you take?	analytical|execution
You're a PM at Facebook. How would you decide whether to remove the profile photo step from the onboarding experience?	analytical
How would you measure success metrics for Facebook Fundraisers?	analytical|execution
You're a PM for Spotify Podcasts. Why did your team add podcasts to Spotify and why before audiobooks? What metrics were used to track the product's success?	analytical|execution
One of our merchants is experiencing increased fraud. How would you address this issue?	analytical|execution
You're a PM of Meta Payments. Average price per transaction is dropping significantly after launching in India and Southeast Asia. How would you define success and decide whether to continue this?	analytical
Design an algorithm to rank ads in the Google Play Store. Include primary and secondary success metrics.	analytical|technical
You're a PM for Instagram Reels. Would you prefer having 100 reels with 1M views each or 1M reels with 100 views each, and why?	analytical|execution
How would you price YouTube Premium?	analytical
Define success metrics for Zoom for Business.	analytical
As a PM at Meta launching a new video conference product, define the success metrics.	analytical|execution
What should be the north star metric for Google Photos?	analytical|technical
You're a PM for Instagram Reels. Why has Meta invested in this product? Should they invest more? What goals and metrics would you track for the next 12 months?	analytical
You're a PM at Trader Joe's. Sales are declining in cities where Instacart and Blue Apron are active. What would you do?	analytical
Imagine you're a PM for Meta. What goals and metrics would you set for Horizon Worlds, a Meta Quest VR game?	analytical|execution
Why do you think Meta invested in Workplace Chat? How would you set goals and measure the success of this product? Additionally, consider a scenario where the number of users sending messages on Workplace Chat decreases, but the total number of messages increases. What could cause this?	analytical
How would you identify core drivers for retention?	analytical
As a Product Manager at Clipboard Health, how would you adjust Lyft's driver payments to maximize net revenue over 12 months?	analytical|technical
You're a PM at Meta. DAU for Instagram is down while MAU is constant. How do you solve for this?	analytical|execution
Meta's office in Menlo Park is considering eliminating either a bus route or an Uber-style rideshare. What metrics would you use to decide and what are the tradeoffs?	analytical
You're a PM at Zoom. What goals and metrics would you track?	analytical
Your company has spent a year on a GenAI product that isn't showing traction. How do you decide whether to keep investing or kill it?	analytical|technical
As an OpenTable PM, how would you prioritize improving the worst post-reservation experiences?	analytical|execution
You're a PM at Meta. Explain why Meta created Rooms, an internal video-chat product similar to Zoom. How would you set goals and measure the success of this product?	analytical
How do you measure whether an LLM or RAG project you worked on is efficient?	analytical|technical
Click-through rate on Netflix is down by 10%. What would you do?	analytical|execution
You're launching Facebook Jobs in two weeks. What key metrics would you track to measure its success?	analytical
You're a PM at United Airlines. How would you identify and solve the biggest problem in the post-booking experience?	analytical
As a PM at Meta, what key metrics would you track for Meta's Workplace Chat?	analytical
You're the PM for Instagram Reels and want to test new advertising formats. What metrics would you track?	analytical|execution
How would you improve fill rate for Flipkart banners?	analytical|execution
You're the PM for Instagram Stories. What is your North Star metric?	analytical|execution
You are a Meta PM. Your team is tasked with ensuring no bad ads are displayed on any Meta application. What goals would you set? How would you measure success?	analytical
How would you improve the quality of Airbnb over the next six months?	analytical|execution
OpenAI is launching AirPods-like hardware with built-in voice AI. How would you set goals and success metrics for it?	analytical|technical
How would you measure the success of Facebook Portal?	analytical|execution
We launched a Gemini tutoring feature for complex skills, and the feedback is highly polarized. Fewer than 10% think it's magical, and most think it's useless. How do you fix it?	analytical|execution
YouTube's average video buffering time has increased by 10%. How would you address this issue?	analytical|execution
Define success metrics for Facebook Pay.	analytical|execution
As a PM, what would you measure to ensure an LLM is correctly executing a user's requested actions?	analytical
How should Google launch a new teleportation product?	analytical|execution
You're the PM for Coinbase. DAU is down by 10%. What do you do to investigate?	analytical|execution
As a PM at Meta, why is it critical to address ads that violate community guidelines and regulations? What metrics would you use to track success in this area?	analytical
Meta’s AI assistant launched six months ago and is meant to become a core experience. As a PM, how would you set goals for it for the next 12 months?	analytical
How do you measure retention?	analytical
You're a PM for Netflix's homepage. How would you set goals and what metrics will you use to measure success?	analytical
You're a PM for Uber Eats. Cart conversation has dropped by 10% in the last 3 months. How would you find the root cause?	analytical|execution
If you were PM for a workplace chat app, what metrics would you use to measure its success?	analytical
You're a PM for a business intelligence system and it has a low NPS (25%). How would you bring it to 75%?	analytical|execution
Signups for your AI platform are growing but production usage is flat. How do you diagnose it?	analytical
How would you measure the success of discovery features on Instagram?	analytical|execution
What north star metric would you track for Facebook Events?	analytical
You're a PM at Meta. How would you measure the success of the 'Report Ad' feature for Ads, considering false positives and false negatives?	analytical
How do you prioritize tasks across the engineering team, product bugs, the product roadmap, and suggestions from leadership?	analytical|execution
How would you measure success for Instagram Shops, excluding ad revenue?	analytical|execution|technical
You're a PM at Zoom for Business. Why does the product exist? What is the north star metric?	analytical
If you were a PM for Workplace, what metrics would you use to define success?	analytical
You're a PM for Horizon Worlds. What metrics do you focus on first?	analytical
Explain how you would measure success for YouTube search.	analytical|execution
OpenAI wants to launch a collaborative workspace for teams within ChatGPT. How would you define success metrics?	analytical|execution|technical
You're the PM of Google Doodles. What would your top three metrics be and why?	analytical
How would you define success for Instagram Reels and what metrics would you use? If Instagram Reels engagement is growing but Instagram Feed engagement is declining, what actions would you take?	analytical|execution
Coinbase's net income is 10% less than it was last month. What would you do?	analytical
How would you improve Buy and Sell Groups on Facebook?	analytical|execution|technical
You're the PM for Amazon's shopping cart. What are the most important metrics for this product?	analytical
How would you measure the success of ChatGPT Search?	analytical
As a PM for Spotify Podcasts, what success metrics would you define? If engagement on Spotify Music is down while engagement on Spotify Podcasts is up, what actions would you take?	analytical|execution
What metrics would you track if we are strategizing an increase in sales of Google's wireless headset?	analytical
The usage of Meta AI within Instagram DMs is up while the usage of Meta AI within the Search Bar of IG Discover page is down. How would you investigate?	analytical
Define success for Meta's local awareness ads.	analytical
How would you measure the success of Facebook Rooms?	analytical|execution
As a PM for Instacart, what potential issues do you foresee after a customer places an order?	analytical|execution|technical
What metrics would you use to measure the success of the virtual card number feature?	analytical
You're the PM for Agoda. Due to increasing failure rates in newer payment methods like wallets and UPI, how would you investigate the cause and what steps would you take to address it?	analytical|execution
How do you develop metrics for a project?	analytical|technical
You're a PM at an e-commerce site. What percentage discount should different customers get during onboarding?	analytical
How would you set a goal for Facebook Marketplace?	analytical|execution
What are the key metrics for a food delivery app, particularly those indicating an oversupply or undersupply of restaurants and orders?	analytical|execution
How would you measure the success of AI implementation at Netflix?	analytical
You're a PM for Meta. How would you measure the success of the onboarding and sign up experience for Facebook.	analytical
What is the most important metric for Airbnb?	analytical
As part of the Netflix PM team, how would we investigate the issue of one million active subscribers not logging into the platform?	analytical|execution
What metrics would you track to evaluate a new ‘Top Picks’ ML feature for Netflix?	analytical|technical
What metrics would you focus on as the PM for an e-commerce store?	analytical
You're a PM at Spotify. How would you diagnose a user-reported connection issue?	analytical|execution|technical
You are launching a strategic app. One month out, internal feedback suggests it isn't ready, with below target metrics including CSAT. What do you do?	analytical|execution
We've noticed a drop off in card usage. Evaluate why this might be happening and propose solutions to address it.	analytical|execution
What are the success metrics for Meta's AI-powered messaging features?	analytical
How would you calculate how much available space exists inside Amazon warehouses that fall within a hurricane path?	analytical|estimation
What metrics would you use to increase posts with comments in a group?	analytical
Estimate the total number of annual hotel bookings made globally on Expedia.	analytical|estimation
If you were the PM for Google Drive, what metrics would you prioritize?	analytical|execution
How would you determine the success of Facebook Videos?	analytical
You're a PM for TikTok and have noticed a drop in daily active users (DAU). How would you investigate?	analytical|execution
How do you define success metrics?	analytical
As a PM at DoorDash, define some goals and metrics for the business.	analytical
As the PM for Hangouts, what would be your next steps after it launched in 2013 with a 3-star rating and polarized reviews?	analytical|execution
How have you changed an opinion or direction using data?	analytical
How would you measure the success of a local ads product at launch?	analytical
How do you reduce false-negative/false-positive cases in an AI product?	analytical|technical
How would you build evals for Deep Research?	analytical|technical
How do you A/B test product announcement emails?	analytical
As the CEO of WhatsApp, what are the top 5 metrics you should focus on to measure the app's success?	analytical
Success for FB Events	analytical
Why do you think Meta built the bell icon for the mobile app? How would you set goals for it and how measure its success?	analytical
As the owner of a gas station observing a sudden surge in customers, reaching four times the usual capacity during peak times, how would you investigate, diagnose, and resolve this issue?	analytical|execution
If you had to create a dashboard for Netflix with only 3 metrics, what would they be?	analytical|execution
Installs are down 35% on DoorDash's iOS app, what do you do?	analytical|execution
You're a PM at Lyft. Your team is responsible for setting the default pick-up location. How would you improve it?	analytical|execution
How do you test a non-deterministic system?	analytical|technical
You're the PM for Facebook. There's been a significant drop in user engagement over the past 10 days. How would you investigate the cause and what steps would you take to address it?	analytical|execution
How would you determine the success of Instagram search?	analytical
Set goals and metrics for Instagram Store. What if purchases increase but engagement drops in other app areas?	analytical|execution
What success metrics would you create for Airbnb's homepage?	analytical
You're a PM of OpenTable's post-booking experience. How would you prioritize and solve their biggest issue?	analytical|execution
What are the most important metrics for Yelp?	analytical
How would you define success metrics for Google Flight Search?	analytical
You are the PM for a new product launch, but internal stakeholders won't have their component ready for the next six months. How would you proceed with the launch?	analytical|execution
As a PM for Instagram stories, how would you set the goal for the team?	analytical|execution
How would you define success for Airbnb's Experiences?	analytical|execution
What would you do if you were a PM at Google Cloud and could only help 3 out of 10 customers?	analytical|execution
Diagnose a 35% drop in retention on Salesforce.	analytical|execution
Design an executive metrics dashboard.	analytical
How would you improve pickups and drop-offs through Uber during large events with over 10,000 people?	analytical|execution
How would you improve engagement for a real estate app like Redfin or Zillow?	analytical|execution
You're a PM at Instagram. How would you diagnose a 10% drop in impressions?	analytical|execution
How would you measure the success of a personalized news feed?	analytical
As a PM for Uber when it was a ride-hailing app, would you expand into Uber Eats?	analytical|execution
In a multi-step funnel with drop-offs at each stage, which stage would you prioritize addressing first?	analytical|execution
How would you handle a situation where qualitative insights contradict quantitative data?	analytical
As a Product Manager for Clickup, analyze the scenario of low return rate of new users and propose solutions to improve metrics such as return rate, average new user sign-up, and daily average usage in the first 15 days.	analytical|execution
How would you decide whether an AI agent is good enough to ship?	analytical|execution
You're a PM for a rideshare app's membership program. How would you identify the most negative member experiences?	analytical
How do you collect user requirements?	analytical|execution
You're a PM at Airbnb. What would you choose as the company's north star metric and why?	analytical
Can a university have a lower overall acceptance rate for female-identifying students, even if every department admits them at a higher rate than others?	analytical
What is the potential market size for a better debit card?	analytical
You're a PM at Spotify. What metrics would you use to decide whether to ship a new song recommendation algorithm?	analytical
You're a PM at Instagram responsible for building the Reels feature. How would you define and measure its success?	analytical
Design a revenue curve for a new Capital One product.	analytical
What are the key metrics you track for the product you currently manage?	analytical|execution
How would you measure the success of Snap Map?	analytical
How would you measure the success of Google Calendar?	analytical
The conversion ratio on OpenTable dipped by 10% in one day. What could be the cause?	analytical|execution
You are a grocery store owner/manager. How do you determine how many self-checkout machines you need?	analytical
You're a PM at Uber responsible for launching Uber Lite, a simpler version of the app. How would you measure success?	analytical
How would you set goals and metrics for Facebook Work Chat?	analytical|execution
Define a north star metric for Airbnb.	analytical
How would you prioritize features in a content moderation tool?	analytical|execution
Design a GTM strategy for our web-based Documents Processor App.	analytical|execution
Facebook is considering adding a 7th reaction. How would you determine its necessity and measure its success?	analytical|execution
What success metrics would you use for Meta Vibes?	analytical
You're a PM at Capital One. How do you measure financial gains or losses in the first year after launching a new product?	analytical
What metrics did you use to train and evaluate your models?	analytical
How much time does a person spend at a traffic intersection during their lifetime?	analytical|estimation
Spotify installs increased 25%. What happened?	analytical|execution
When do you consider a design review completed?	analytical|execution
What would you set as the goals for Facebook hashtags?	analytical|execution
You're a PM for ESPN's website and you see a decline in web traffic by 30%. What would you do?	analytical|execution
10x the model capability, 10x the cost. Go.	analytical|estimation
It's your first day as a Google PM. Users are complaining that the internet is slow. What will you do?	analytical
How do you set expectations on a project?	analytical|execution
You are a Gmail PM and discover that traffic has dropped 10% on a Monday morning. What do you do?	analytical|execution
How would you set goals for an Instagram shop?	analytical|execution
For a new vertical such as peer-to-peer car rental at a super-app like Grab, what metrics would you examine in the first six months to assess its potential?	analytical|execution
You're the PM for 99 Deliveries, the logistics branch of 99 in Brazil. How would you define success for this product?	analytical|execution
You are helping Netflix introduce an ACH payment method in the United States. What test would you conduct to help them determine whether ACH should be generally available?	analytical|execution
Diagnose a 25% decrease in song listens on Spotify.	analytical|execution
Is high churn okay on Shopify?	analytical
How would you run a promotion to increase top-line, in-store revenue for Target, decide what to promote, and run the experiment?	analytical
Define relevant metrics for COVID-related searches on Google.	analytical
You're the PM for Facebook Rooms. What goals would you set for the next 6 months?	analytical|execution|technical
How would you set goals and metrics for Facebook Rooms?	analytical|execution
How would you measure the success of data insights presented to a B2B customer regarding their organization's health?	analytical
Amazon orders are down 25% - what do you do?	analytical|execution
As the PM for the newsfeed, how would you decide whether to show more videos or events?	analytical|execution
Imagine you're the PM for Uber Lite in a city of your choice. What metrics would you define to measure success?	analytical
Uber Eats introduced a new promotional tab in their app. How would you measure its success?	analytical
If a vulture’s head size were to double, what impact would this have on its survival and adaptation? Use root cause analysis (RCA) to explain.	analytical
You're an analyst at the government's health department. How would you distribute 5,000 vaccines among 100,000 people?	analytical
Uber booking rates have dropped by 10%. How would you address this?	analytical|execution
YouTube DAUs are falling. What do you do?	analytical|execution
You're a PM at Amazon notified of losing customers. How would you improve the customer journey and experience?	analytical|execution
Define the goals and success metrics for the default pick-up location pin feature.	analytical
Diagnose a 45% drop in ride orders on Lyft.	analytical|execution
As the PM of a startup that matches people for music collaborations, how would you measure success?	analytical
Explain a feature you've launched.	analytical|execution
Diagnose a 25% decrease in free sign ups on Notion.	analytical|execution
You're a PM at Booking.com. A sales manager reports that the app is returning a 404 error. How would you investigate the issue?	analytical
How would you measure the success of Google search results?	analytical
Discuss how you managed an end-to-end product design to launch.	analytical|execution
You're a PM at Lyft and want to deploy a ride-sharing service using a self-driving car in Palo Alto. How would you choose around 10 pickup and drop-off locations, assuming routes are safe and pre-programmed?	analytical|execution
Has the work-from-home model and COVID-19 impacted workforce productivity, and by how much?	analytical
How would you determine the success of LinkedIn's Job feature?	analytical
Design a competitor product to Spotify.	analytical
You're a PM for FB Audio Room, what metrics would you measure?	analytical|execution
If a competitor introduces a new feature, excluding user feedback and engagement metrics, what other data sources would you analyze to decide on developing a similar feature?	analytical
What metrics would you track upon launching a new e-commerce website and why?	analytical
Diagnose a 20% drop in Facebook Groups usage.	analytical|execution
How will you address your API limits? Describe all possible scenarios regarding customers, technology, and suppliers.	analytical|execution|technical
How would you debug a decline in sales and decide whether to build a new feature or not?	analytical|execution
You're a PM at LinkedIn in 2018, launching LinkedIn Live Video. How would you determine success?	analytical
What is the benefit of A/B testing?	analytical
You're a PM at Twitter, investigate a drop of 5% in tweets.	analytical|execution
How would you measure improvements made to Facebook Messenger?	analytical
How can we better understand how a chatbot works in the real world, especially around tool use, hallucinations, and inappropriate responses?	analytical|technical
What metrics would you consider for designing a robot at Facebook?	analytical|execution|technical
You lead all functions for X product, what metrics would your weekly dashboard include?	analytical
How would you set goals and measure success for Webex?	analytical
You're an early PM at Facebook. How would you evaluate the launching of its feed?	analytical
How would you improve shipment tracking on Amazon?	analytical|execution
As the head of product at a children's museum, what would you do to address the feedback that engagement is down?	analytical|execution
Should Facebook launch a 2D gaming product?	analytical|execution
Given experiment results, how do you decide whether to ship the feature?	analytical
You’re the PM for a subscription meal delivery service. Customer lifetime value has been decreasing MoM. Talk through how you'd investigate and find solutions.	analytical|execution
Events created are down 100% on Facebook - why?	analytical|execution
Diagnose a 40% increase in first month churn on HelloFresh.	analytical|execution
Imagine AirBnB is launching in a new region. Define success metrics for a one-page dashboard for executives.	analytical
Diagnose a 25% drop in conversion on Wealthsimple's landing page.	analytical|execution
Estimate how much bandwidth is needed for launching YouTube TV.	analytical|execution
How would you measure the success of EdX's search bar?	analytical
What are the needs of the modern treasurer?	analytical|technical
Measure the success of the iPad Pro.	analytical
Diagnose 23andMe's 33% drop in conversion.	analytical|execution
How would you measure the success of Asana's feature improvement to their ticketing system?	analytical
How do you define success metrics when launching a new feature?	analytical
How would you integrate an email marketing tool with a CRM like Salesforce, HubSpot, or Zoho?	analytical|execution
Help a premium airline with declining bookings in the business category.	analytical|execution
What are the metrics for contextual search on Instagram?	analytical
Uber is planning to launch a shuttle service in Bangalore, India. How should Uber go about it and which key metrics should they track to measure success?	analytical
Why are online orders on The New Yorker down 30%?	analytical|execution
What is a good North Star metric for the COO of a delivery company like FedEx, UPS, or Delhivery to monitor ground operations?	analytical
You’re a PM at CarGurus. You launched in Canada 8 months ago and conversions are lower in Canada than the US. What would you do?	analytical|execution
How would you check for bias in your data?	analytical|technical
How would you design an experiment to validate the success of a new landing page?	analytical
You're called in by the government of India to design the Cowin portal. What top features would you integrate for partner personas? What key metrics would indicate the platform's success and how would these metrics vary with user personas?	analytical
Intercom introduced a feature to engage with users over SMS. How would you measure its success?	analytical
You're a PM for sponsored product ads. How would you improve the fill rate on listings pages?	analytical
As a member of the product team at Scribe who receives user research indicating some users use the platform to build help centers, explain how you would assess building end-to-end help center functionality, including research, scoping features, and creating a roadmap with a team of four engineers and one product designer.	analytical|execution
You're the key decision maker at Google Pay, India. Imagine demonetization has been announced again for the Rs. 100 note. What actions would you take immediately, in the short term, and in the long term?	analytical|execution
Diagnose a 35% drop in usage on Invision.	analytical|execution
Measure the success of the Cybertruck announcement.	analytical
How did COVID-19 affect Amazon?	analytical
What are some common biases that might invalidate an experiment?	analytical
Build a table management system.	analytical|execution|technical
Diagnose a 25% decrease in conversions on Opencare.	analytical|execution
How would you increase per user spending by 25% on an e-commerce website?	analytical|execution
You are in charge of the purchase experience at Back Market. A colleague tells you a lot of users try to buy large quantities of products from sellers. He thinks we need to build a checkout funnel with invoicing to serve these users. What do you do?	analytical|execution
How would you measure the success of insights provided for an enterprise messaging app targeted toward admins?	analytical
Diagnose a 35% decrease in email open rates on SendGrid.	analytical|execution
How many lane divider stripes are there on the German autobahn?	analytical
Why did Codecademy's signups increase by 15%?	analytical
Measure the success of StickerGiant's webpage.	analytical
You're a PM with two engineers, and enterprise customers won't adopt your product due to an unclear roadmap. Your engineers are already working hard on a task outlined. What would you do?	execution
A large enterprise customer wants to integrate Sierra, what would you build first and why?	execution
How would you create a short-term roadmap when production issues, sales pressure, and customer demands conflict?	execution
If you noticed a 10% decrease in an app’s conversion rate, what steps would you take to investigate and resolve the issue?	execution
How would you prioritise platform requests from multiple stakeholders?	execution|behavioral
How do you take a requirement/feature and execute end-to-end?	execution
How do you decide when the scope is ambiguous?	execution
You're a PM for an X-ray analysis software. You face user complaints about slow result processing times. How would you address this?	execution
Rides are decreasing in a market by 20%, how would you diagnose that?	execution|analytical
How do you decide whether a change is complex or lightweight?	execution
How do you handle the tradeoff between speed vs robustness of engineering delivery?	execution
Assume the model needs a 20% precision improvement in 2 weeks to 1 month and you have 8 to 10 contractors. How would you approach it, what data would you use, and how would you leverage the team?	execution|analytical
How did you prioritize tech resourcing for competing projects?	execution|behavioral
Design an LLM inference batching system	technical
Design TikTok.	technical
How would you build TinyURL?	technical
Design Facebook Messenger.	technical
Design Slack.	technical
What metrics would you track to evaluate the performance of your ML pipeline?	technical
What is an API and how does it work?	technical
If Spotify were integrating Sierra for its customer support chatbot, what would that technical system look like?	technical
Design Uber.	technical
Design the system architecture for WhatsApp.	technical
Design an Instagram Ranking Model	technical
Design a newsfeed system.	technical
Design Uber Eats.	technical
Design a RAG system for file search.	technical
Estimate the amount of storage needed for Google Photos.	technical|estimation
How would you determine the pay structure for data labeling teams?	technical
Design an API for Customer Relationship Management (CRM).	technical
Design DocuSign.	technical
Design a Real-Time Voice AI	technical
Design an AB test system.	technical
Roblox has users in different languages and a machine learning system for auto-translation. Design a system that would automatically translate between different people on different servers.	technical
Design Twilio.	technical
Design a high-level system for Gemini responding to a user query.	technical
Design a messaging platform.	technical
Design a system for an Alexa-enabled Peloton. Define the APIs, system architecture, and explain the various components.	technical
Design a real time monitoring system with AI in part of it.	technical
How would you design Perplexity's system?	technical
If you were building an autocomplete experience, how would you use underlying data to predict the next word a person is going to type?	technical
Design the architecture for a hardware device that measures temperature and social distance among employees in warehouses during COVID.	technical
Design a language learning app for Meta.	technical
How would you evaluate a RAG pipeline?	technical|analytical
What changes when you scale a system from 1 to 100?	technical
Design a product similar to Google Docs for photo editing collaboration.	technical
Walk me through what systems are being touched when a customer with a multi-currency wallet is attempting a conversion.	technical
Design a birthday app for Facebook.	technical
Pick an airport and estimate the number of people going through the security scan every day.	technical|estimation
Design the best slippers.	technical
How would you approach making a deterministic workflow system more configurable and AI-enabled?	technical
Define the flow from order booking to delivery, including installation, for a customized drinking water purifier.	technical
What are the top 3 technology trends that will change the landscape in the next decade?	technical
How would you explain cloud computing to your grandmother?	technical
What happens when you navigate to a website?	technical
How does Google Maps compute ETA?	technical
How would you handle hallucinations in a generative AI model deployed to users?	technical
What's the effect of adjusting an LLM's context window size?	technical
How does Google Docs work?	technical
Why is Gmail search slower than Google search?	technical
What's your approach to prompt engineering?	technical
How would you convey insights and the methods used to a non-technical audience?	technical|analytical
You're the PM for an AI agent that autonomously resolves customer support tickets. How would you design the evaluation framework before launch and after?	technical
What are the ethical risks of deploying agentic AI systems in high-stakes environments?	technical
Design the backend architecture for Spotify.	technical
What are the key technical elements and considerations required to develop a push notification system for an app?	technical
What technical contributions have you made to a project?	technical
Walk me through the backend architecture of an AI product.	technical
Design a newsfeed algorithm for Google.	technical
How would you explain what an OS is to your grandmother?	technical
What are the risks of assuming LLMs think or feel like humans?	technical
How would you adapt a generative AI model to perform well in a specific domain?	technical
How do you A/B test a new feature?	technical
Tell me about a time you handled a difficult technical stakeholder.	technical
What is DevOps?	technical
Walk me through the technical architecture of your product.	technical
What is the difference between NoSQL and SQL?	technical
What is a technical challenge you faced in your previous project?	technical
What are the challenges in ensuring generative AI doesn’t produce harmful or unsafe content, and how would you address them?	technical
Explain Deep Learning to a non-technical audience.	technical
Agents are getting powerful enough to take real actions on a user's behalf. How do you decide what to automate versus what keeps a human in the loop and how does that line move over time?	technical
As an Admin, what key metrics would you consider crucial for evaluating Uber's success in a newly launched city?	technical
What is the best way to connect SQL databases and why?	technical
Describe what happens when you type a URL into your browser and press Enter.	technical
Design the system for a ticket selling web application.	technical
Design a web service for asynchronous communication.	technical
How would you detect a fraudulent transaction in a given geography where users mostly spend online?	technical
What are the differences between TCP and UDP?	technical
What's the difference between an API and an SDK?	technical
Design the architecture for Google Maps to load in under 100ms.	technical
How would you address a latency problem?	technical
How do you determine the necessary sample size for an A/B test?	technical
Explain how to train and deploy an ML model for license plate detection for customer pick-up orders at a retail store. How do you decide between on-premise versus cloud deployment?	technical
How would you build a system for running experiments such as A/B tests on an app or website?	technical
What is cloud gaming?	technical
What are some endpoints Robinhood has?	technical
When building an app for millions of users, would you deploy the ML model on the server side or client side?	technical
An engineer wants to make a major change to the ranking algorithm. How would you evaluate it?	technical
What are three endpoints on Discord?	technical
What is your experience with machine learning?	technical
Imagine you're conducting a user survey. What do you do if you can't get 'enough' respondents?	technical
How would you integrate LinkedIn with Cisco Webex to display user profiles on Webex during meetings?	technical
What are three endpoints on YouTube?	technical
Design a food truck's front-end and backend system.	technical
What happens, technically, when someone does a Google Search?	technical
Develop an algorithm for a radio station to select the next song from a database of over one million songs, given that only one input is allowed from the user on the landing page.	technical
Tell me about a technical project that you've done that you are passionate about.	technical
What are the implications of collecting excessive user data or too many survey responses?	technical
What are some endpoints on Amazon.com?	technical
Go into detail about a login endpoint.	technical
List an example of one endpoint on Twitch.	technical
Describe an endpoint and provide two examples.	technical
If I know coding.	technical
Estimate the number of restaurants in San Francisco.	estimation
Estimate how much it costs to run Youtube for a day	estimation
Estimate the total internet bandwidth required for a campus of 1000 graduate students.	estimation
Estimate the number of trees in the city of Delhi.	estimation
Estimate the annual cost of managing Google Photos. What factors would you consider in your calculation?	estimation
How many parking spots are there in San Francisco?	estimation
How many grocery stores are required in a metropolitan city?	estimation
Estimate Airbnb's Revenue	estimation
Estimate the number of people who use Google Search to find a new job.	estimation
Estimate the number of Zomato food delivery drivers in Bangalore, India.	estimation
You're a PM for Gmail. Your team won a communications contract with a 10,000-person colony on Mars. Estimate the necessary network bandwidth.	estimation
Estimate the number of apps available in the Play Store.	estimation
Estimate the number of credit card users in India.	estimation
Estimate the number of tires purchased annually by a large car dealership in San Jose, California.	estimation
Estimate the number of restaurants in Bengaluru, India.	estimation
Pick a Capital One product. Estimate the monthly revenue per customer.	estimation
Estimate the bandwidth requirements for Google Maps.	estimation
Estimate Self-Driving Cars	estimation
How many tennis balls can fit in an airplane?	estimation
How many ping pong balls can fit in a helicopter?	estimation
Estimate the market size for Google Fi.	estimation
How much does Meta (Facebook) spend to acquire one new user?	estimation
How many ping pong balls fit in a helicopter?	estimation
Estimate the number of mutual follows an average TikTok user has.	estimation
Estimate the number of high school students in the US.	estimation
How many drones would be needed to deliver all FedEx packages in the US?	estimation
Estimate the daily number of transactions in the US.	estimation
How much storage does Google Maps' Street View require?	estimation
Estimate Facebook's yearly advertising revenue.	estimation
How would you estimate the number of Slack users?	estimation
How much does it cost Google to run Google Photos?	estimation
How long would it take to fill an Olympic swimming pool with water from a garden hose?	estimation
Estimate the number of cinema tickets sold in the US in one year.	estimation
You're launching a bike-sharing service in a city of your choice. How many bikes would you need?	estimation
Pick an airport and estimate the number of people going through the metal detectors in a day.	estimation
How many bikes are needed to launch a bike-sharing service in NYC?	estimation
What is the total number of airports in the US and globally?	estimation
Estimate how many productivity hours are lost per year due to traffic.	estimation
What is the total addressable market (TAM) for Google Translate?	estimation
Azure provides HPC and wants to maximize its usage in the energy sector. What would be your strategy to ensure all energy sector clients move to HPC instead of AWS services?	estimation
Estimate the number of potholes in continental USA.	estimation
How many Slack messages are sent per day?	estimation
Estimate the circumference of the Earth at the Equator.	estimation
How much laundry detergent is used globally each year?	estimation
What's the size of the food delivery market in the United States?	estimation
How many windows do you estimate exist in Tehran?	estimation
Estimate the number of daily flights from London to Dubai.	estimation
How many deliveries does Uber Eats make per day?	estimation
Estimate the total storage used by Dropbox.	estimation
Estimate the bandwidth required to support Spotify.	estimation
Estimate the time to move 100 petabytes of data from the East Coast to the West Coast.	estimation
How many Hershey's chocolate bars were sold in the US last year?	estimation
How many rides happen on Uber each month?	estimation
How many 'likes' happen on Instagram each day?	estimation
How many weddings does the average American attend in their lifetime?	estimation
How many grains of rice are in a 10kg bag?	estimation
Estimate the number of people entering India.	estimation
Estimate the potential number of rides per month for e-scooter rentals in San Francisco.	estimation
Estimate the number of pieces of candy given out in your city.	estimation
How big is the market for Dropbox for SMBs?	estimation
How many bottles of wine are opened per day?	estimation
How many calls are received per day?	estimation
How much oil, in barrels per year, does the United States import?	estimation
How many people are on Facebook at any given time?	estimation
How many breaths do we take each day?	estimation
Estimate the bandwidth (bits/s) of a 747 crossing the Atlantic filled with CDROMs.	estimation
Explain how RAG works.	technical
What methods or metrics do you use to evaluate how well your LLM performs?	technical
Define hallucinations in LLMs.	technical
What Gen AI skills do you think will be critical in the next year?	technical
How do AI evals work?	technical
Users complain Gemini is “confident but wrong.” How would you fix this?	technical
How do you keep up with the evolving landscape of artificial intelligence news?	technical
How do you use AI?	technical
How would you prevent the system from reinforcing harmful biases?	technical
How would you improve an Azure Data product of your choice using AI?	technical|productSense
What LLMs or AI agents do you use, and why?	technical
How do you evaluate a Gen AI system?	technical
What factors do you evaluate before deciding whether to build, fine-tune, or buy a generative AI model?	technical
What are general applications for AI within customer support?	technical
How do you decide whether a problem should be solved using AI, generative AI, an agent-based system, traditional programming, or just a simple rule-based approach?	technical
Are you familiar with AI prototyping? Which tools or platforms have you used, and what has your experience been with them so far?	technical
Can AI be used alongside existing human and rules-based processes rather than replacing them immediately?	technical
How would you approach building proactive AI?	technical
Critique an AI app.	technical|productSense
Suppose your generative model needs to process very long inputs that exceed typical context limits. How would you approach managing or compressing that information effectively?	technical
How would you reduce alert fatigue in Microsoft OneSoc?	technical
What do you know about Responsible AI principles and existing regulations governing AI use?	technical
How can AI help this business intelligence team do its work better?	technical|analytical
What experience do you have with AI projects/automations?	technical
What Responsible AI considerations are most important for building and maintaining customer trust in our products?	technical
Session Data Analysis.	technical
Explain auto-regression.	technical
Why would you use RAG versus fine-tuning?	technical
How do you handle imbalanced data?	technical
How would you measure the success of Discord's new game purchasing feature?	technical
What were your key takeaways from the LLM paper we sent you? How would you think about working with engineering on something like that?	technical|behavioral
Did you do prompt fine tuning?	technical
What is a perceptron?	technical
What is the difference between virtual accounts and notional pooling?	technical
What are some recent trends you've come across in liquidity solutions?	technical
You're a PM at Fivetran. Prepare a presentation explaining one of Fivetran's connectors.	technical
What does the Signup endpoint on Facebook do?	technical
How do you engage customers throughout discovery and development?	behavioral
How do you work with engineering?	behavioral
How do you partner with sales?	behavioral
Walk me through the roles on your AI project team and how you'd handle training an LLM on data that includes usernames and emails.	behavioral|technical
How would you ensure a delivery driver delivers over 200 packages in an 8-hour day?	execution
Can you explain how 15-minute speedy delivery apps operate?	execution
Tell me about a time when data helped you make a decision.	execution|analytical
You are the lead for recommending notifications to an existing news app. Describe how the product works, the technologies used, how the system decides what notifications to send, and how you would test it.	execution
How have you led teams at scale to improve models or algorithms post-training, especially using contractors?	technical|behavioral
Tell me about a project from lead to cash where you delivered a solution to achieve certain business results. How did you measure success?	behavioral|analytical
Tell me about a time you used data to diagnose and solve a problem.	analytical
What would you do if you didn't have access to the exact data you need?	analytical
Tell me about your analytical skills.	analytical
Create a friction log for Stripe Subscriptions.	productSense
What are the pros and cons of Apple Maps versus Google Maps?	productSense
How would you sell Glean to a CTO?	behavioral
How would you sell on-prem vs the cloud?	behavioral
Implement Stripe Checkout.	technical
Top Salaries by Department	technical
Fraudulent Transactions	technical
Debug and extend a Python codebase by adding an async exponential retry mechanism with timeouts and backoff so failures are retried until success.	technical
Given a nested merchandise catalog dictionary, extract attributes for a specific item and traverse related items recursively to build the full relationship tree.	technical
How would you design an A/B test for a new campaign?	analytical
Describe a situation where using an A/B test would be appropriate.	analytical
What are the z-tests and t-tests?	analytical
Design a database schema for a fitness app.	technical
What do you think about AI?	productStrategy
Walk me through one of your most recent projects.	behavioral
"""#
}
