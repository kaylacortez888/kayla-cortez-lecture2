---
title: "M04"
author: "Kayla Cortez"
date: '`r format(Sys.time())`'
format: 
  html: 
    toc: true
    toc-depth: 4
    number-sections: true
    code-link: true
    embed-resources: true
editor: visual
execute: 
  freeze: auto
---

## N-day Active Users

``` sql
SELECT COUNT (DISTINCT user_pseudo_id) AS n_daya_active_users
FROM 'ncma-cpp-spring.analytics_385372747.events_*'
WHERE _TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
AND EXISTS (
SELECT 1
FROM UNNEST (e.event_params) ep
WHERE ep.key = 'engagement_time_msec'
AND COALESCE (ep.value.int_value, 0) > 0
    )
```

```{r}
library(knitr)
knitr::include_graphics("N-day Active Users Results.png")
```

### Questions for N-day Active Users

-   what it does

    -   What the query does is that it is focusing on two days which is February 17 and February 18 (these dates will be used for all the queries shown on this html M04). This query was referenced BigQuery Sample in order to help monitor active users which is measured if they trigger at least one event (engagement_time_msec \> 0), by having it at least trigger one event it removes visits that did not have interactions.

-   what the output means

    -   During the time frame of February 17 and 18 there was 14 active users that triggered at least one event.

-   why it’s useful

    -   It is useful because to understand the engaged audience size and as we can see it is 14. This is useful for the NCMA website because it is focusing on engagement rather than websites that are lead generation or e-commerce.

-   key assumption/caveat (as relevant)

    -   With the Query we are assuming that engagement tracking does work correctly and there are no bugs that need to be fixed.

## N-day Inactive users

``` sql
WITH users_in_window AS (
SELECT DISTINCT user-pseudo_id
FROM 'ncma-cpp-spring.analytics_385372747.events_*'
WHERE -TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
) .
engaged_users AS (
SELECT DISTINCT user_pseudo_id
FROM 'ncma-cpp-spring.analytics_385372747.events_*' e
WHERE _TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
AND EXISTS (
SELECT 1
FROM UNNEST (e. event_params) ep
WHERE ep.key = 'engagement_time_msec'
AND COALESCE(ep.value.int_value,
0) > O
-
SELECT
COUNT (*) AS n_day_inactive_users
FROM users_in_window
LEFT JOIN engaged_users e USING (user-pseudo_id)
WHERE e. user-pseudo_id IS NULL;
```

```{r}
library(knitr)
knitr::include_graphics("N-day Inactive users Results.png")
```

### Questions for N-day Inactive users

-   what it does

-   This one is adding on to do the previous query where we are looking into inactive users for February 17 and February 18. This shows users that had events but they did really have any genuine engagement time.

-   what the output means

-   For the two days we had 21 inactive users, this means that we had low-quality visits.

-   why it’s useful

-   It is useful in comparing how many people visit our website, was the engagement high quality, or low quality? How can we address it since comparing to the first query of N-day Active Users which had 14 \< N-day Inactive users 21.

## Total Users and New Users

``` sql
WITH per_user AS(
SELECT
user-pseudo_id,
MAX (IF(event_name = 'first_visit'
,1, 0)) AS is_new_user
FROM 'ncma-cpp-spring.analytics_385372747.events_*'
WHERE -TABLE_SUFFIX BETWEEN '20260217' AND
'20260218'
GROUP BY user-pseudo_id
SELECT
COUNT (*) AS total_users,
SUM (is_new_user) AS new_users
FROM per_user;
```

```{r}
library(knitr)
knitr::include_graphics("Total Users and New Users Results.png")
```

### Questions for Total Users and New Users

-   what it does

-   The Query scans the events of each user and sees if it triggered a new user event. The Query counts both how many users are on website and how many of them are new.

-   what the output means

-   The output shows is that on February 17 and February 18 we had 35 users and of those 35 only 25 of them are new users.

-   why it’s useful

-   It is useful because it creates of table of how many users we had in total and how many of them are new users. This is great if we are trying to see how many new users are we reaching.

## Page Location

``` sql
SELECT TIMESTAMP_MICROS(event_timestamp) AS event_time,
(SELECT ep.value.string_value
FROM UNNEST (event_params) ep
WHERE ep.key = 'page_location'
LIMIT 1) AS page_location
FROM ncma-cpp-spring.analytics_385372747.events_*'
WHERE event_name = 'page_view'
AND _TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
LIMIT 5;
```

```{r}
library(knitr)
knitr::include_graphics("Page Location Results 1.png")
knitr::include_graphics("Page Location Results 2.png")
```

### Questions for

-   what it does

-   The query has an array of page_locaion lives is in event_params and extract the value for each page_view event. With each event it converts the raw time stamp into event_time.

-   what the output means

-   The output shows two columns event_time and page_location, which showcases the time the page was viewed and the URL along with it.

-   why it’s useful

-   It helps for future debugging such as seeing what pages are viewed and do those pages URLs correct.

## Event Firing

``` sql
SELECT
event_date,
STRING_AGG(DISTINCT event_name,'
… 'ORDER BY event_name) AS events_seen
FROM 'ncma-cpp-spring.analytics_385372747.events_*'
WHERE _TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
GROUP BY event_date
ORDER BY event_date;
```

```{r}
library(knitr)
knitr::include_graphics("Event Firing Results.png")
```

### Questions for Event Firing

-   what it does

-   Event firing is grouping the events by event_date and looks at each event_name that ends up being recorded without having duplicates. STRING_AGG helps seperate the events with a comma. So one day would have the events that were seen.

-   what the output means

-   The outputs shows what events have been seen at least once.

-   why it’s useful

-   It is useful because if there are any tracking issues it will be great to detect them.

-   key assumption/caveat (as relevant)

-   Based on what we can see with the output, there is actually tracking issues because there is not products being sold at the moment. Primary focus of the website is engagement.

## Users and Page View

``` sql
WITH daily_users AS( SELECT
event_date,
COUNT (DISTINCT user-pseudo_id) AS users,
FROM 'ncma-cpp-spring.analytics_385372747.events_*'
WHERE _TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
GROUP BY event_date), daily-pageviews AS (
SELECT
event_date,
COUNT (*) AS
pageviews
FROM 'ncma-cpp-spring.analytics_385372747.events_*
WHERE event_name = 'page_view'
AND -TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
GROUP BY event_date
SELECT
u.event_date,
u. users,
IFNULL(p.pageviews, 0) AS pageviews
FROM daily_users u
LEFT JOIN daily-pageviews
ON u. event_date = p.event_date
ORDER BY u.event date;
```

```{r}
library(knitr)
knitr::include_graphics("Users and PageView Results.png")
```

### Questions for Users and Page View

-   what it does

-   The query calculates the number of unique users and page_view events for each day and joins them together into one table.

-   what the output means

-   It helps identify if changes in traffic are driven by fewer users and engagement. This is done by dividing pages by user.

    -   Exmaple, Feb 17: 43 / 17 = roughly 2.53 pages per user.

-   why it’s useful

-   It is useful because is show simple traffic performance view. This is more overall activity and engagement.

## Top 5 Events

``` sql
WITH counts AS (
SELECT
event_date, event_name,
COUNT (*) AS events
FROM' noma-cpp-spring.analytics_385372747.events_*'
WHERE _TABLE_SUFFIX BETWEEN '20260217' AND '20260218'
GROUP BY event_date, event_name
SELECT
event_date, event_name, events,
RANK ()
OVER (PARTITION BY event_date ORDER BY events DESC) AS rnk
FROM counts
QUALIFY rnk <= 5
ORDER BY event_date, rnk
LIMIT 5;
```

```{r}
library(knitr)
knitr::include_graphics("Top 5 Events Results.png")
```

### Questions for Top 5 Events

-   what it does

-   It counts events per event_date and event_name and it filter the top 5 per day after being ranked.

-   what the output means

-   It shows 5 events and ranks them based how many time the event happens that date day by descending order.

-   why it’s useful

-   It is useful because it help find any spikes that is worth investigating. Such as events that were not expect and needs to be fixed.

## Unique Users That Trigger Events

``` sql
SELECT
event_name,
APPROX_COUNT_DISTINCT (user-pseudo_id) AS approx_users
FROM 'ncma-cpp-spring.analytics_385372747.events_*'
WHERE -TABLE_SUFFIX BETWEEN '20260217' AND
20260218
GROUP BY event_name
ORDER BY approx_users DESC
LIMIT 5;
```

```{r}
library(knitr)
knitr::include_graphics("Unique Users That Trigger Events Results.png")
```

### Questions for

-   what it does

-   For each event_name it estimates how many distinct user_pseudo_id is triggered.

-   what the output means

-   It means that there is an estimated users triggering each event.

-   why it’s useful

-   It helps answer questions such as how many users are triggering each event from session_start, page_view, first_view, view_item, and user_engagement.