SELECT *
FROM {{ ref('mart_product_engagement') }}
WHERE virtual_pt_sessions_finalised != (
    virtual_pt_sessions_completed
    + virtual_pt_session_no_shows
    + virtual_pt_sessions_cancelled
)
OR in_person_pt_sessions_finalised != (
    in_person_pt_sessions_completed
    + in_person_pt_session_no_shows
    + in_person_pt_sessions_cancelled
)