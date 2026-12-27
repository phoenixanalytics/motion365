WITH eligible_users AS (
    SELECT
        user_id
    FROM {{ ref('dim_users') }}
    WHERE account_status != 'spam'
),

workout_activity AS (
    SELECT 
        W.event_date,
        W.user_id,
        W.workout_started,
        W.workout_completed,
        W.workout_abandoned
    FROM {{ ref('fct_workout_playbacks') }} W
    INNER JOIN eligible_users U
        ON W.user_id = U.user_id
),

workout_metrics AS (
    SELECT 
        D.period_grain,
        D.period_start,
        COUNT(DISTINCT CASE WHEN A.workout_started = 1 THEN A.user_id END) AS users_started_workout,
        COALESCE(SUM(A.workout_started), 0) AS workouts_started,
        COALESCE(SUM(CASE WHEN A.workout_started = 1 AND A.workout_completed = 1 THEN 1 ELSE 0 END), 0) AS workouts_completed,
        COALESCE(SUM(A.workout_abandoned), 0) AS workouts_abandoned
    FROM {{ ref('int_reporting_dates') }} D
    LEFT JOIN workout_activity A
        ON D.dt = A.event_date
    GROUP BY
        D.period_grain,
        D.period_start
),

feature_activity AS (
    SELECT 
        E.event_date,
        E.user_id,
        E.video_favourited_count,
        E.collection_created_count,
        E.video_added_to_collection_count,
        E.goal_created_count,
        E.progress_dashboard_viewed_count,
        E.recommendation_clicked_count
FROM {{ ref('fct_feature_engagement') }} E
INNER JOIN eligible_users U
    ON E.user_id = U.user_id
),

feature_adoption_metrics AS (
    SELECT 
        D.period_grain,
        D.period_start,
        COUNT(DISTINCT CASE WHEN A.video_favourited_count > 0 THEN A.user_id END) AS favourites_adoption,
        COALESCE(SUM(A.video_favourited_count), 0) AS videos_favourited,
        COUNT(DISTINCT CASE WHEN A.collection_created_count > 0 THEN A.user_id END) AS collections_adoption,
        COALESCE(SUM(A.collection_created_count), 0) AS collections_created,
        COUNT(DISTINCT CASE WHEN A.video_added_to_collection_count > 0 THEN A.user_id END) AS collections_utilisation,
        COALESCE(SUM(A.video_added_to_collection_count), 0) AS videos_added_to_collections,
        COUNT(DISTINCT CASE WHEN A.goal_created_count > 0 THEN A.user_id END) AS goals_adoption,
        COALESCE(SUM(A.goal_created_count), 0) AS goals_created,
        COUNT(DISTINCT CASE WHEN A.progress_dashboard_viewed_count > 0 THEN A.user_id END) AS progress_dashboard_adoption,
        COALESCE(SUM(A.progress_dashboard_viewed_count), 0) AS progress_dashboard_views,
        COUNT(DISTINCT CASE WHEN A.recommendation_clicked_count > 0 THEN A.user_id END) AS recommendation_adoption,
        COALESCE(SUM(A.recommendation_clicked_count), 0) AS recommendation_clicks
    FROM {{ ref('int_reporting_dates') }} D
    LEFT JOIN feature_activity A
        ON D.dt = A.event_date
    GROUP BY
        D.period_grain,
        D.period_start
),

pt_session_activity AS (
    SELECT
        P.scheduled_start_date,
        P.pt_session_id,
        P.user_id,
        P.session_type,
        P.session_status,
        P.completed_session_flag AS pt_session_completed,
        CASE WHEN P.session_status = 'no_show' THEN 1 ELSE 0 END AS pt_session_no_show,
        CASE WHEN P.session_status = 'cancelled' THEN 1 ELSE 0 END AS pt_session_cancelled,
        P.forfeited_session_flag
    FROM {{ ref('fct_pt_sessions') }} P
    INNER JOIN eligible_users U
        ON P.user_id = U.user_id
),

pt_session_metrics AS (
    SELECT D.period_grain,
            D.period_start,
            COUNT(DISTINCT CASE WHEN session_type = 'virtual' THEN P.user_id END) AS virtual_pt_users,
            COUNT(CASE WHEN session_type = 'virtual' THEN P.pt_session_id END) AS virtual_pt_sessions_scheduled,
            COUNT(CASE WHEN session_type = 'virtual' AND P.session_status IN ('completed', 'cancelled', 'no_show')
                THEN P.pt_session_id END) AS virtual_pt_sessions_finalised,
            COALESCE(SUM(CASE WHEN session_type = 'virtual' THEN P.pt_session_completed END), 0) AS virtual_pt_sessions_completed,
            COALESCE(SUM(CASE WHEN session_type = 'virtual' THEN P.pt_session_no_show END), 0) AS virtual_pt_session_no_shows,
            COALESCE(SUM(CASE WHEN session_type = 'virtual' THEN P.pt_session_cancelled END), 0) AS virtual_pt_sessions_cancelled,
            COALESCE(SUM(CASE WHEN session_type = 'virtual' THEN P.forfeited_session_flag END), 0) AS virtual_forfeited_pt_sessions,
            COUNT(DISTINCT CASE WHEN session_type = 'in_person' THEN P.user_id END) AS in_person_pt_users,
            COUNT(CASE WHEN session_type = 'in_person' THEN P.pt_session_id END) AS in_person_pt_sessions_scheduled,
            COUNT(CASE WHEN session_type = 'in_person' AND P.session_status IN ('completed', 'cancelled', 'no_show')
                THEN P.pt_session_id END) AS in_person_pt_sessions_finalised,
            COALESCE(SUM(CASE WHEN session_type = 'in_person' THEN P.pt_session_completed END), 0) AS in_person_pt_sessions_completed,
            COALESCE(SUM(CASE WHEN session_type = 'in_person' THEN P.pt_session_no_show END), 0) AS in_person_pt_session_no_shows,
            COALESCE(SUM(CASE WHEN session_type = 'in_person' THEN P.pt_session_cancelled END), 0) AS in_person_pt_sessions_cancelled,
            COALESCE(SUM(CASE WHEN session_type = 'in_person' THEN P.forfeited_session_flag END), 0) AS in_person_forfeited_pt_sessions
    FROM {{ ref('int_reporting_dates') }} D
    LEFT JOIN pt_session_activity P
        ON D.dt = P.scheduled_start_date
    GROUP BY
        D.period_grain,
        D.period_start
)


SELECT 
    W.period_grain,
    W.period_start,
    W.users_started_workout,
    W.workouts_started,
    W.workouts_completed,
    ROUND(W.workouts_completed / NULLIF(W.workouts_started, 0) * 100, 2) AS workout_completion_rate,
    W.workouts_abandoned,
    F.favourites_adoption,
    F.videos_favourited,
    F.collections_adoption,
    F.collections_created,
    F.collections_utilisation,
    F.videos_added_to_collections,
    F.goals_adoption,
    F.goals_created,
    F.progress_dashboard_adoption,
    F.progress_dashboard_views,
    F.recommendation_adoption,
    F.recommendation_clicks,
    P.virtual_pt_users,
    P.virtual_pt_sessions_scheduled,
    P.virtual_pt_sessions_finalised,
    P.virtual_pt_sessions_completed,
    ROUND(P.virtual_pt_sessions_completed / NULLIF(P.virtual_pt_sessions_finalised, 0) * 100, 2) AS virtual_pt_session_completion_rate,
    P.virtual_pt_session_no_shows,
    P.virtual_pt_sessions_cancelled,
    ROUND(P.virtual_pt_sessions_cancelled / NULLIF(P.virtual_pt_sessions_finalised, 0) * 100, 2) AS virtual_pt_session_cancellation_rate,
    P.virtual_forfeited_pt_sessions,
    P.in_person_pt_users,
    P.in_person_pt_sessions_scheduled,
    P.in_person_pt_sessions_finalised,
    P.in_person_pt_sessions_completed,
    ROUND(P.in_person_pt_sessions_completed / NULLIF(P.in_person_pt_sessions_finalised, 0) * 100, 2) AS in_person_pt_session_completion_rate,
    P.in_person_pt_session_no_shows,
    P.in_person_pt_sessions_cancelled,
    ROUND(P.in_person_pt_sessions_cancelled / NULLIF(P.in_person_pt_sessions_finalised, 0) * 100, 2) AS in_person_pt_session_cancellation_rate,
    P.in_person_forfeited_pt_sessions
FROM workout_metrics W
LEFT JOIN feature_adoption_metrics F
    ON W.period_grain = F.period_grain
    AND W.period_start = F.period_start
LEFT JOIN pt_session_metrics P
    ON W.period_grain = P.period_grain
    AND W.period_start = P.period_start




