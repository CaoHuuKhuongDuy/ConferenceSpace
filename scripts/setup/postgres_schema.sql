--
-- PostgreSQL database dump
--

\restrict ru80sDxzcSeeSJbv48O3rRam4OnFF5tWWfQIpNBr2ZSGiV9BUFobQA7L8b8v3pr

-- Dumped from database version 15.14
-- Dumped by pg_dump version 15.14

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: ai; Type: SCHEMA; Schema: -; Owner: -
--

CREATE SCHEMA ai;


--
-- Name: pg_trgm; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pg_trgm WITH SCHEMA public;


--
-- Name: EXTENSION pg_trgm; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pg_trgm IS 'text similarity measurement and index searching based on trigrams';


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_messages; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.ai_messages (
    id integer NOT NULL,
    thread_id text NOT NULL,
    sequence_no integer NOT NULL,
    message_id text NOT NULL,
    role character varying(16) NOT NULL,
    parts jsonb NOT NULL,
    token_count integer,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_ai_messages_role CHECK (((role)::text = ANY ((ARRAY['system'::character varying, 'user'::character varying, 'assistant'::character varying, 'tool'::character varying])::text[])))
);


--
-- Name: ai_messages_id_seq; Type: SEQUENCE; Schema: ai; Owner: -
--

CREATE SEQUENCE ai.ai_messages_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ai_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: ai; Owner: -
--

ALTER SEQUENCE ai.ai_messages_id_seq OWNED BY ai.ai_messages.id;


--
-- Name: ai_sessions; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.ai_sessions (
    thread_id text NOT NULL,
    user_id bigint NOT NULL,
    user_email text NOT NULL,
    model character varying(128) NOT NULL,
    trace_id uuid NOT NULL,
    rolling_summary text,
    status character varying(16) DEFAULT 'active'::character varying NOT NULL,
    pending_tool_call jsonb,
    started_at timestamp with time zone DEFAULT now() NOT NULL,
    last_activity_at timestamp with time zone DEFAULT now() NOT NULL,
    turn_count integer DEFAULT 0 NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    title text DEFAULT 'New Conversation'::text NOT NULL,
    CONSTRAINT ck_ai_sessions_status CHECK (((status)::text = ANY ((ARRAY['active'::character varying, 'waiting_tool'::character varying, 'closed'::character varying, 'expired'::character varying])::text[])))
);


--
-- Name: ai_tool_audit; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.ai_tool_audit (
    id integer NOT NULL,
    thread_id text NOT NULL,
    tool_call_id text NOT NULL,
    tool_name text NOT NULL,
    tool_input jsonb NOT NULL,
    status character varying(32) NOT NULL,
    output jsonb,
    error_text text,
    user_id bigint NOT NULL,
    user_email text NOT NULL,
    requested_at timestamp with time zone NOT NULL,
    completed_at timestamp with time zone,
    trace_id uuid NOT NULL,
    source character varying(16) DEFAULT 'client'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_ai_tool_audit_status CHECK (((status)::text = ANY ((ARRAY['requested'::character varying, 'output-available'::character varying, 'output-error'::character varying, 'timeout'::character varying, 'denied'::character varying, 'unregistered'::character varying])::text[])))
);


--
-- Name: ai_tool_audit_id_seq; Type: SEQUENCE; Schema: ai; Owner: -
--

CREATE SEQUENCE ai.ai_tool_audit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: ai_tool_audit_id_seq; Type: SEQUENCE OWNED BY; Schema: ai; Owner: -
--

ALTER SEQUENCE ai.ai_tool_audit_id_seq OWNED BY ai.ai_tool_audit.id;


--
-- Name: gating_runs; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.gating_runs (
    id uuid NOT NULL,
    conference_id bigint NOT NULL,
    submission_id bigint,
    actor_id text NOT NULL,
    mode character varying(16) NOT NULL,
    source text NOT NULL,
    verdict character varying(16) NOT NULL,
    decision text,
    score double precision,
    policy_hash text NOT NULL,
    input_fingerprint text NOT NULL,
    error_detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    CONSTRAINT ck_gating_runs_mode CHECK (((mode)::text = ANY ((ARRAY['advisory'::character varying, 'gate'::character varying])::text[]))),
    CONSTRAINT ck_gating_runs_verdict CHECK (((verdict)::text = ANY ((ARRAY['pass'::character varying, 'warn'::character varying, 'block'::character varying, 'error'::character varying])::text[])))
);


--
-- Name: gating_stage_records; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.gating_stage_records (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    stage_name text NOT NULL,
    status character varying(16) NOT NULL,
    input_hash text,
    output_hash text,
    duration_ms integer,
    detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_gating_stage_records_status CHECK (((status)::text = ANY ((ARRAY['ok'::character varying, 'skipped'::character varying, 'blocked'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: paper_annotation_artifacts; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.paper_annotation_artifacts (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    actor_id text NOT NULL,
    submission_state_fingerprint text NOT NULL,
    artifact_json jsonb NOT NULL,
    generated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: paper_annotation_runs; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.paper_annotation_runs (
    id uuid NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    actor_id text NOT NULL,
    submission_state_fingerprint text NOT NULL,
    status character varying(16) NOT NULL,
    request_json jsonb NOT NULL,
    error_detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    CONSTRAINT ck_paper_annotation_runs_status CHECK (((status)::text = ANY ((ARRAY['completed'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: paper_annotation_stage_records; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.paper_annotation_stage_records (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    stage_name text NOT NULL,
    status character varying(16) NOT NULL,
    detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_paper_annotation_stage_records_status CHECK (((status)::text = ANY ((ARRAY['ok'::character varying, 'skipped'::character varying, 'blocked'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: review_quality_audit_runs; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.review_quality_audit_runs (
    id uuid NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    actor_id text NOT NULL,
    mode character varying(32) NOT NULL,
    status character varying(16) NOT NULL,
    result_status character varying(16),
    request_json jsonb NOT NULL,
    response_json jsonb,
    error_detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    CONSTRAINT ck_review_quality_audit_runs_mode CHECK (((mode)::text = ANY ((ARRAY['draft_save'::character varying, 'submit_preflight'::character varying, 'submit_enforcement'::character varying])::text[]))),
    CONSTRAINT ck_review_quality_audit_runs_result_status CHECK ((((result_status)::text = ANY ((ARRAY['pass'::character varying, 'warn'::character varying, 'block'::character varying])::text[])) OR (result_status IS NULL))),
    CONSTRAINT ck_review_quality_audit_runs_status CHECK (((status)::text = ANY ((ARRAY['completed'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: reviewer_briefing_artifacts; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.reviewer_briefing_artifacts (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    actor_id text NOT NULL,
    submission_state_fingerprint text NOT NULL,
    artifact_json jsonb NOT NULL,
    generated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: reviewer_briefing_runs; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.reviewer_briefing_runs (
    id uuid NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    actor_id text NOT NULL,
    submission_state_fingerprint text NOT NULL,
    status character varying(16) NOT NULL,
    request_json jsonb NOT NULL,
    error_detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    CONSTRAINT ck_reviewer_briefing_runs_status CHECK (((status)::text = ANY ((ARRAY['completed'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: reviewer_briefing_stage_records; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.reviewer_briefing_stage_records (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    stage_name text NOT NULL,
    status character varying(16) NOT NULL,
    detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_reviewer_briefing_stage_records_status CHECK (((status)::text = ANY ((ARRAY['ok'::character varying, 'skipped'::character varying, 'blocked'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: reviewer_initial_analysis_artifacts; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.reviewer_initial_analysis_artifacts (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    actor_id text NOT NULL,
    submission_state_fingerprint text NOT NULL,
    artifact_json jsonb NOT NULL,
    generated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: reviewer_initial_analysis_runs; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.reviewer_initial_analysis_runs (
    id uuid NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    actor_id text NOT NULL,
    submission_state_fingerprint text NOT NULL,
    status character varying(16) NOT NULL,
    request_json jsonb NOT NULL,
    error_detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    completed_at timestamp with time zone,
    CONSTRAINT ck_reviewer_initial_analysis_runs_status CHECK (((status)::text = ANY ((ARRAY['completed'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: reviewer_initial_analysis_stage_records; Type: TABLE; Schema: ai; Owner: -
--

CREATE TABLE ai.reviewer_initial_analysis_stage_records (
    id uuid NOT NULL,
    run_id uuid NOT NULL,
    stage_name text NOT NULL,
    status character varying(16) NOT NULL,
    detail jsonb,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT ck_reviewer_initial_analysis_stage_records_status CHECK (((status)::text = ANY ((ARRAY['ok'::character varying, 'skipped'::character varying, 'blocked'::character varying, 'failed'::character varying])::text[])))
);


--
-- Name: ai_service_alembic_version; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_service_alembic_version (
    version_num character varying(32) NOT NULL
);


--
-- Name: auth_tokens; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auth_tokens (
    id bigint NOT NULL,
    user_email text NOT NULL,
    token text NOT NULL,
    token_type text NOT NULL,
    expires_at timestamp with time zone NOT NULL,
    used_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT auth_tokens_token_type_check CHECK ((token_type = ANY (ARRAY['password_reset'::text, 'email_verification'::text])))
);


--
-- Name: auth_tokens_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auth_tokens_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auth_tokens_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auth_tokens_id_seq OWNED BY public.auth_tokens.id;


--
-- Name: coi_dirty_scopes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coi_dirty_scopes (
    conference_id bigint NOT NULL,
    scope_type character varying(20) NOT NULL,
    scope_key character varying(64) NOT NULL,
    submission_id bigint,
    reviewer_id bigint,
    reason text DEFAULT ''::text NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT coi_dirty_scopes_check CHECK (((((scope_type)::text = 'conference'::text) AND ((scope_key)::text = 'all'::text) AND (submission_id IS NULL) AND (reviewer_id IS NULL)) OR (((scope_type)::text = 'submission'::text) AND (submission_id IS NOT NULL) AND (reviewer_id IS NULL)) OR (((scope_type)::text = 'reviewer'::text) AND (reviewer_id IS NOT NULL) AND (submission_id IS NULL)))),
    CONSTRAINT coi_dirty_scopes_scope_type_check CHECK (((scope_type)::text = ANY ((ARRAY['conference'::character varying, 'submission'::character varying, 'reviewer'::character varying])::text[])))
);


--
-- Name: coi_refresh_state; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coi_refresh_state (
    conference_id bigint NOT NULL,
    last_rebuild_at timestamp with time zone NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: coi_relationships; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.coi_relationships (
    id integer NOT NULL,
    conference_id integer NOT NULL,
    reviewer_id integer NOT NULL,
    author_email character varying(255) NOT NULL,
    submission_id integer,
    relationship_type character varying(50) NOT NULL,
    severity character varying(20) NOT NULL,
    description text NOT NULL,
    evidence jsonb DEFAULT '[]'::jsonb,
    start_date date,
    end_date date,
    detected_by character varying(50) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: TABLE coi_relationships; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.coi_relationships IS 'Stores detected conflicts of interest between reviewers and authors';


--
-- Name: COLUMN coi_relationships.relationship_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.coi_relationships.relationship_type IS 'Type: co_author, same_organization, advisor_advisee, collaborator, declared, self_author, citation, review_history';


--
-- Name: COLUMN coi_relationships.severity; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.coi_relationships.severity IS 'Severity level: high, medium, low, none';


--
-- Name: COLUMN coi_relationships.detected_by; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.coi_relationships.detected_by IS 'Name of detector that found this conflict: self_author, declared_conflicts, relationship';


--
-- Name: coi_relationships_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.coi_relationships_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: coi_relationships_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.coi_relationships_id_seq OWNED BY public.coi_relationships.id;


--
-- Name: conference_bookmarks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_bookmarks (
    id integer NOT NULL,
    conference_id integer NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    user_email character varying(255) NOT NULL
);


--
-- Name: conference_bookmarks_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conference_bookmarks_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conference_bookmarks_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conference_bookmarks_id_seq OWNED BY public.conference_bookmarks.id;


--
-- Name: conference_config_templates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_config_templates (
    template_id bigint NOT NULL,
    owner_email text NOT NULL,
    name text NOT NULL,
    description text DEFAULT ''::text NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: conference_config_templates_template_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conference_config_templates_template_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conference_config_templates_template_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conference_config_templates_template_id_seq OWNED BY public.conference_config_templates.template_id;


--
-- Name: conference_reviewers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_reviewers (
    id integer NOT NULL,
    user_id integer NOT NULL,
    conference_id integer NOT NULL,
    domain text[] DEFAULT '{}'::text[],
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    status character varying(50) DEFAULT 'pending'::character varying NOT NULL
);


--
-- Name: conference_reviewers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conference_reviewers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conference_reviewers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conference_reviewers_id_seq OWNED BY public.conference_reviewers.id;


--
-- Name: conference_submissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_submissions (
    submission_id integer NOT NULL,
    author character varying(255) NOT NULL,
    domain text[] DEFAULT '{}'::text[],
    status character varying(50) DEFAULT 'draft'::character varying NOT NULL,
    link text,
    information jsonb DEFAULT '{}'::jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    conference_id integer DEFAULT 0 NOT NULL,
    title character varying(500) DEFAULT ''::character varying NOT NULL,
    abstract text DEFAULT ''::text NOT NULL,
    file_path text,
    file_original_name text,
    file_size bigint,
    file_mime_type text,
    file_uploaded_at timestamp with time zone,
    track text,
    cover_letter_path text,
    cover_letter_original_name text,
    cover_letter_size bigint,
    cover_letter_mime_type text,
    cover_letter_uploaded_at timestamp with time zone,
    rebuttal_phase character varying(50) DEFAULT 'awaiting'::character varying NOT NULL,
    rebuttal_general_response text,
    camera_ready_path character varying(500),
    camera_ready_original_name character varying(255),
    camera_ready_size bigint,
    camera_ready_mime_type character varying(100),
    camera_ready_uploaded_at timestamp with time zone
);


--
-- Name: COLUMN conference_submissions.track; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conference_submissions.track IS 'The track/category this submission belongs to (must be one of the conference tracks)';


--
-- Name: COLUMN conference_submissions.cover_letter_path; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conference_submissions.cover_letter_path IS 'Path to the uploaded cover letter file (optional)';


--
-- Name: COLUMN conference_submissions.cover_letter_original_name; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conference_submissions.cover_letter_original_name IS 'Original filename of the cover letter';


--
-- Name: COLUMN conference_submissions.cover_letter_size; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conference_submissions.cover_letter_size IS 'Size of the cover letter file in bytes';


--
-- Name: COLUMN conference_submissions.cover_letter_mime_type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conference_submissions.cover_letter_mime_type IS 'MIME type of the cover letter (PDF, DOCX, or TXT)';


--
-- Name: COLUMN conference_submissions.cover_letter_uploaded_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conference_submissions.cover_letter_uploaded_at IS 'Timestamp when the cover letter was uploaded';


--
-- Name: conference_submissions_submission_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conference_submissions_submission_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conference_submissions_submission_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conference_submissions_submission_id_seq OWNED BY public.conference_submissions.submission_id;


--
-- Name: conference_user_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conference_user_roles (
    id integer NOT NULL,
    conference_id integer NOT NULL,
    user_id integer,
    user_email character varying(255) NOT NULL,
    role character varying(50) NOT NULL,
    status character varying(50) DEFAULT 'active'::character varying NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


--
-- Name: conference_user_roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conference_user_roles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conference_user_roles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conference_user_roles_id_seq OWNED BY public.conference_user_roles.id;


--
-- Name: conferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.conferences (
    conference_id integer NOT NULL,
    chair character varying(255) NOT NULL,
    configurations jsonb DEFAULT '{}'::jsonb,
    domain text[] DEFAULT '{}'::text[],
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    title character varying(255),
    acronym character varying(50),
    description text,
    primary_contact integer,
    area_chair integer,
    co_chairs text[] DEFAULT '{}'::text[],
    tracks text[] DEFAULT '{}'::text[],
    status character varying(50) DEFAULT 'open'::character varying NOT NULL,
    venue character varying(500) DEFAULT ''::character varying,
    rebuttal_enabled boolean DEFAULT false NOT NULL,
    rebuttal_phase character varying(20) DEFAULT 'not_started'::character varying NOT NULL,
    rebuttal_start_at timestamp with time zone,
    rebuttal_deadline timestamp with time zone,
    char_limit_general integer DEFAULT 3000 NOT NULL,
    char_limit_per_point integer DEFAULT 1000 NOT NULL,
    allow_discussion boolean DEFAULT false NOT NULL,
    CONSTRAINT check_conference_status CHECK (((status)::text = ANY ((ARRAY['draft'::character varying, 'open'::character varying, 'reviewing'::character varying, 'completed'::character varying, 'archived'::character varying])::text[])))
);


--
-- Name: COLUMN conferences.tracks; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conferences.tracks IS 'List of tracks/categories available in this conference';


--
-- Name: COLUMN conferences.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.conferences.status IS 'Conference status: draft (not yet published), open (accepting submissions), reviewing (submissions closed, under review), completed (conference finished), archived (hidden from active lists)';


--
-- Name: conferences_conference_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.conferences_conference_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: conferences_conference_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.conferences_conference_id_seq OWNED BY public.conferences.conference_id;


--
-- Name: discussion_messages; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discussion_messages (
    id bigint NOT NULL,
    thread_id bigint NOT NULL,
    author_id bigint NOT NULL,
    content text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: discussion_messages_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.discussion_messages_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: discussion_messages_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.discussion_messages_id_seq OWNED BY public.discussion_messages.id;


--
-- Name: discussion_threads; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discussion_threads (
    id bigint NOT NULL,
    submission_id bigint NOT NULL,
    reviewer_id bigint NOT NULL,
    conference_id bigint NOT NULL,
    title character varying(255) NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    visibility character varying(20) DEFAULT 'reviewers'::character varying NOT NULL
);


--
-- Name: discussion_threads_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.discussion_threads_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: discussion_threads_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.discussion_threads_id_seq OWNED BY public.discussion_threads.id;


--
-- Name: external_invitations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.external_invitations (
    id integer NOT NULL,
    conference_id integer NOT NULL,
    role character varying(20) NOT NULL,
    scholar_id character varying(50),
    name character varying(255) NOT NULL,
    email character varying(255),
    affiliation character varying(500),
    profile_url character varying(500),
    status character varying(20) DEFAULT 'pending'::character varying NOT NULL,
    invited_by integer NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now(),
    fields_of_study text[] DEFAULT '{}'::text[] NOT NULL,
    invitation_token character varying(64),
    invitation_token_expires_at timestamp without time zone,
    invitation_token_used_at timestamp without time zone,
    accepted_user_id integer
);


--
-- Name: external_invitations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.external_invitations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: external_invitations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.external_invitations_id_seq OWNED BY public.external_invitations.id;


--
-- Name: notification_preferences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notification_preferences (
    id integer NOT NULL,
    user_email character varying(255) NOT NULL,
    submission_received boolean DEFAULT true,
    review_assigned boolean DEFAULT true,
    review_submitted boolean DEFAULT true,
    paper_accepted boolean DEFAULT true,
    paper_rejected boolean DEFAULT true,
    deadline_reminder boolean DEFAULT true,
    status_change boolean DEFAULT true,
    email_notifications boolean DEFAULT false,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);


--
-- Name: TABLE notification_preferences; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.notification_preferences IS 'Stores user preferences for notification types';


--
-- Name: notification_preferences_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notification_preferences_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notification_preferences_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notification_preferences_id_seq OWNED BY public.notification_preferences.id;


--
-- Name: notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.notifications (
    id integer NOT NULL,
    user_email character varying(255) NOT NULL,
    type character varying(50) NOT NULL,
    title character varying(255) NOT NULL,
    message text NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb,
    read boolean DEFAULT false,
    action_url text,
    conference_id integer,
    created_at timestamp with time zone DEFAULT now()
);


--
-- Name: TABLE notifications; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.notifications IS 'Stores user notifications for conference events';


--
-- Name: COLUMN notifications.type; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.notifications.type IS 'Type of notification: submission_received, review_assigned, review_submitted, paper_accepted, paper_rejected, deadline_reminder, status_change';


--
-- Name: COLUMN notifications.metadata; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.notifications.metadata IS 'Additional JSON data specific to the notification type (e.g., submission_id, conference_id)';


--
-- Name: notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.notifications_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: notifications_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.notifications_id_seq OWNED BY public.notifications.id;


--
-- Name: paper_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.paper_assignments (
    id bigint NOT NULL,
    conference_id bigint NOT NULL,
    submission_id bigint NOT NULL,
    reviewer_id bigint NOT NULL,
    score numeric(5,4) DEFAULT 0.0,
    status character varying(50) DEFAULT 'pending'::character varying NOT NULL,
    assigned_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    completed_at timestamp without time zone,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    review_status character varying(50),
    review_score numeric(4,2),
    review_data jsonb DEFAULT '{}'::jsonb,
    review_submitted_at timestamp without time zone,
    rebuttal_status character varying(50) DEFAULT 'none'::character varying NOT NULL,
    rebuttal_submitted_at timestamp with time zone,
    rebuttal_acknowledged_at timestamp with time zone,
    post_rebuttal_score integer,
    post_rebuttal_recommendation character varying(20),
    post_rebuttal_comment text,
    post_rebuttal_updated_at timestamp with time zone,
    review_audit_state jsonb DEFAULT '{"dismissed_warnings": []}'::jsonb NOT NULL,
    metadata jsonb,
    decline_reason text,
    decline_category character varying(50) DEFAULT NULL::character varying,
    responded_at timestamp without time zone,
    CONSTRAINT chk_review_score CHECK ((((review_score >= 0.00) AND (review_score <= 10.00)) OR (review_score IS NULL))),
    CONSTRAINT chk_review_status CHECK ((((review_status)::text = ANY ((ARRAY['draft'::character varying, 'submitted'::character varying])::text[])) OR (review_status IS NULL))),
    CONSTRAINT chk_status CHECK (((status)::text = ANY ((ARRAY['suggested'::character varying, 'pending'::character varying, 'accepted'::character varying, 'declined'::character varying, 'completed'::character varying])::text[])))
);


--
-- Name: TABLE paper_assignments; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON TABLE public.paper_assignments IS 'Stores paper-reviewer assignments';


--
-- Name: COLUMN paper_assignments.score; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.paper_assignments.score IS 'Similarity score between paper and reviewer (0.0 to 1.0)';


--
-- Name: COLUMN paper_assignments.status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.paper_assignments.status IS 'Assignment status: pending, accepted, declined, completed';


--
-- Name: COLUMN paper_assignments.review_status; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.paper_assignments.review_status IS 'Review status: draft, submitted, or null if not started';


--
-- Name: COLUMN paper_assignments.review_score; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.paper_assignments.review_score IS 'Overall review score from 0.00 to 10.00';


--
-- Name: COLUMN paper_assignments.review_data; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.paper_assignments.review_data IS 'JSONB containing criteria scores, feedback, recommendation, and confidence';


--
-- Name: COLUMN paper_assignments.review_submitted_at; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.paper_assignments.review_submitted_at IS 'Timestamp when review was submitted (finalized)';


--
-- Name: COLUMN paper_assignments.review_audit_state; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON COLUMN public.paper_assignments.review_audit_state IS 'Backend-owned review audit metadata such as dismissed warning fingerprints';


--
-- Name: CONSTRAINT chk_status ON paper_assignments; Type: COMMENT; Schema: public; Owner: -
--

COMMENT ON CONSTRAINT chk_status ON public.paper_assignments IS 'Assignment status: suggested (awaiting chair confirmation), pending (confirmed, awaiting reviewer), accepted, declined, completed';


--
-- Name: paper_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.paper_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: paper_assignments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.paper_assignments_id_seq OWNED BY public.paper_assignments.id;


--
-- Name: rebuttal_points; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.rebuttal_points (
    id bigint NOT NULL,
    submission_id bigint NOT NULL,
    conference_id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    point_id character varying(100) NOT NULL,
    category character varying(50),
    section character varying(100),
    original_comment text,
    author_response text,
    status character varying(50) DEFAULT 'pending_review'::character varying NOT NULL,
    reviewer_acknowledged boolean DEFAULT false NOT NULL,
    reviewer_note text,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: rebuttal_points_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.rebuttal_points_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: rebuttal_points_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.rebuttal_points_id_seq OWNED BY public.rebuttal_points.id;


--
-- Name: review_audit_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.review_audit_events (
    id bigint NOT NULL,
    assignment_id bigint NOT NULL,
    conference_id bigint NOT NULL,
    actor_id bigint NOT NULL,
    actor_email text NOT NULL,
    event_type character varying(64) NOT NULL,
    payload jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    CONSTRAINT review_audit_events_event_type_check CHECK (((event_type)::text = ANY ((ARRAY['warning_dismissed'::character varying, 'warning_undismissed'::character varying, 'submit_override_after_audit_failure'::character varying])::text[])))
);


--
-- Name: review_audit_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.review_audit_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: review_audit_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.review_audit_events_id_seq OWNED BY public.review_audit_events.id;


--
-- Name: schema_migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.schema_migrations (
    version bigint NOT NULL,
    dirty boolean NOT NULL
);


--
-- Name: scholar_papers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scholar_papers (
    id integer NOT NULL,
    semantic_scholar_id character varying(100) NOT NULL,
    title text NOT NULL,
    abstract text,
    venue text,
    year integer,
    citation_count integer DEFAULT 0,
    url text,
    authors jsonb,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: scholar_papers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scholar_papers_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: scholar_papers_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scholar_papers_id_seq OWNED BY public.scholar_papers.id;


--
-- Name: scholar_profile_papers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scholar_profile_papers (
    profile_id integer NOT NULL,
    paper_id integer NOT NULL
);


--
-- Name: scholar_profiles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.scholar_profiles (
    id integer NOT NULL,
    user_id integer NOT NULL,
    semantic_scholar_id character varying(100) NOT NULL,
    name character varying(255) NOT NULL,
    affiliations text[],
    paper_count integer DEFAULT 0,
    citation_count integer DEFAULT 0,
    h_index integer DEFAULT 0,
    url text,
    created_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp with time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: scholar_profiles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.scholar_profiles_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: scholar_profiles_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.scholar_profiles_id_seq OWNED BY public.scholar_profiles.id;


--
-- Name: semantic_scholar_cache; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.semantic_scholar_cache (
    id integer NOT NULL,
    cache_key character varying(255) NOT NULL,
    cache_type character varying(50) NOT NULL,
    data jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT now(),
    updated_at timestamp without time zone DEFAULT now()
);


--
-- Name: semantic_scholar_cache_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.semantic_scholar_cache_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: semantic_scholar_cache_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.semantic_scholar_cache_id_seq OWNED BY public.semantic_scholar_cache.id;


--
-- Name: usage_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usage_events (
    id bigint NOT NULL,
    session_id text NOT NULL,
    user_id bigint,
    role character varying(32),
    event_name character varying(160) NOT NULL,
    page_path text,
    entity_type character varying(64),
    entity_id text,
    success boolean DEFAULT true NOT NULL,
    metadata jsonb DEFAULT '{}'::jsonb NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL
);


--
-- Name: usage_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usage_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usage_events_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usage_events_id_seq OWNED BY public.usage_events.id;


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    user_id integer NOT NULL,
    email character varying(255) NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    domain text[] DEFAULT '{}'::text[],
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    hashed_password character varying(255) DEFAULT ''::character varying NOT NULL,
    semantic_scholar_id character varying(50),
    profile_sync_status character varying(20) DEFAULT NULL::character varying,
    email_verified boolean DEFAULT false NOT NULL
);


--
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_user_id_seq OWNED BY public.users.user_id;


--
-- Name: ai_messages id; Type: DEFAULT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_messages ALTER COLUMN id SET DEFAULT nextval('ai.ai_messages_id_seq'::regclass);


--
-- Name: ai_tool_audit id; Type: DEFAULT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_tool_audit ALTER COLUMN id SET DEFAULT nextval('ai.ai_tool_audit_id_seq'::regclass);


--
-- Name: auth_tokens id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_tokens ALTER COLUMN id SET DEFAULT nextval('public.auth_tokens_id_seq'::regclass);


--
-- Name: coi_relationships id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coi_relationships ALTER COLUMN id SET DEFAULT nextval('public.coi_relationships_id_seq'::regclass);


--
-- Name: conference_bookmarks id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_bookmarks ALTER COLUMN id SET DEFAULT nextval('public.conference_bookmarks_id_seq'::regclass);


--
-- Name: conference_config_templates template_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_config_templates ALTER COLUMN template_id SET DEFAULT nextval('public.conference_config_templates_template_id_seq'::regclass);


--
-- Name: conference_reviewers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_reviewers ALTER COLUMN id SET DEFAULT nextval('public.conference_reviewers_id_seq'::regclass);


--
-- Name: conference_submissions submission_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_submissions ALTER COLUMN submission_id SET DEFAULT nextval('public.conference_submissions_submission_id_seq'::regclass);


--
-- Name: conference_user_roles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_user_roles ALTER COLUMN id SET DEFAULT nextval('public.conference_user_roles_id_seq'::regclass);


--
-- Name: conferences conference_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conferences ALTER COLUMN conference_id SET DEFAULT nextval('public.conferences_conference_id_seq'::regclass);


--
-- Name: discussion_messages id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_messages ALTER COLUMN id SET DEFAULT nextval('public.discussion_messages_id_seq'::regclass);


--
-- Name: discussion_threads id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_threads ALTER COLUMN id SET DEFAULT nextval('public.discussion_threads_id_seq'::regclass);


--
-- Name: external_invitations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_invitations ALTER COLUMN id SET DEFAULT nextval('public.external_invitations_id_seq'::regclass);


--
-- Name: notification_preferences id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_preferences ALTER COLUMN id SET DEFAULT nextval('public.notification_preferences_id_seq'::regclass);


--
-- Name: notifications id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications ALTER COLUMN id SET DEFAULT nextval('public.notifications_id_seq'::regclass);


--
-- Name: paper_assignments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_assignments ALTER COLUMN id SET DEFAULT nextval('public.paper_assignments_id_seq'::regclass);


--
-- Name: rebuttal_points id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rebuttal_points ALTER COLUMN id SET DEFAULT nextval('public.rebuttal_points_id_seq'::regclass);


--
-- Name: review_audit_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_audit_events ALTER COLUMN id SET DEFAULT nextval('public.review_audit_events_id_seq'::regclass);


--
-- Name: scholar_papers id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_papers ALTER COLUMN id SET DEFAULT nextval('public.scholar_papers_id_seq'::regclass);


--
-- Name: scholar_profiles id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profiles ALTER COLUMN id SET DEFAULT nextval('public.scholar_profiles_id_seq'::regclass);


--
-- Name: semantic_scholar_cache id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.semantic_scholar_cache ALTER COLUMN id SET DEFAULT nextval('public.semantic_scholar_cache_id_seq'::regclass);


--
-- Name: usage_events id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usage_events ALTER COLUMN id SET DEFAULT nextval('public.usage_events_id_seq'::regclass);


--
-- Name: users user_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN user_id SET DEFAULT nextval('public.users_user_id_seq'::regclass);


--
-- Name: ai_messages ai_messages_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_messages
    ADD CONSTRAINT ai_messages_pkey PRIMARY KEY (id);


--
-- Name: ai_sessions ai_sessions_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_sessions
    ADD CONSTRAINT ai_sessions_pkey PRIMARY KEY (thread_id);


--
-- Name: ai_tool_audit ai_tool_audit_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_tool_audit
    ADD CONSTRAINT ai_tool_audit_pkey PRIMARY KEY (id);


--
-- Name: gating_runs gating_runs_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.gating_runs
    ADD CONSTRAINT gating_runs_pkey PRIMARY KEY (id);


--
-- Name: gating_stage_records gating_stage_records_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.gating_stage_records
    ADD CONSTRAINT gating_stage_records_pkey PRIMARY KEY (id);


--
-- Name: paper_annotation_artifacts paper_annotation_artifacts_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.paper_annotation_artifacts
    ADD CONSTRAINT paper_annotation_artifacts_pkey PRIMARY KEY (id);


--
-- Name: paper_annotation_runs paper_annotation_runs_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.paper_annotation_runs
    ADD CONSTRAINT paper_annotation_runs_pkey PRIMARY KEY (id);


--
-- Name: paper_annotation_stage_records paper_annotation_stage_records_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.paper_annotation_stage_records
    ADD CONSTRAINT paper_annotation_stage_records_pkey PRIMARY KEY (id);


--
-- Name: review_quality_audit_runs review_quality_audit_runs_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.review_quality_audit_runs
    ADD CONSTRAINT review_quality_audit_runs_pkey PRIMARY KEY (id);


--
-- Name: reviewer_briefing_artifacts reviewer_briefing_artifacts_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_briefing_artifacts
    ADD CONSTRAINT reviewer_briefing_artifacts_pkey PRIMARY KEY (id);


--
-- Name: reviewer_briefing_runs reviewer_briefing_runs_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_briefing_runs
    ADD CONSTRAINT reviewer_briefing_runs_pkey PRIMARY KEY (id);


--
-- Name: reviewer_briefing_stage_records reviewer_briefing_stage_records_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_briefing_stage_records
    ADD CONSTRAINT reviewer_briefing_stage_records_pkey PRIMARY KEY (id);


--
-- Name: reviewer_initial_analysis_artifacts reviewer_initial_analysis_artifacts_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_initial_analysis_artifacts
    ADD CONSTRAINT reviewer_initial_analysis_artifacts_pkey PRIMARY KEY (id);


--
-- Name: reviewer_initial_analysis_runs reviewer_initial_analysis_runs_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_initial_analysis_runs
    ADD CONSTRAINT reviewer_initial_analysis_runs_pkey PRIMARY KEY (id);


--
-- Name: reviewer_initial_analysis_stage_records reviewer_initial_analysis_stage_records_pkey; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_initial_analysis_stage_records
    ADD CONSTRAINT reviewer_initial_analysis_stage_records_pkey PRIMARY KEY (id);


--
-- Name: ai_messages uq_ai_messages_thread_message_id; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_messages
    ADD CONSTRAINT uq_ai_messages_thread_message_id UNIQUE (thread_id, message_id);


--
-- Name: ai_messages uq_ai_messages_thread_seq; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_messages
    ADD CONSTRAINT uq_ai_messages_thread_seq UNIQUE (thread_id, sequence_no);


--
-- Name: ai_tool_audit uq_ai_tool_audit_call; Type: CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_tool_audit
    ADD CONSTRAINT uq_ai_tool_audit_call UNIQUE (thread_id, tool_call_id);


--
-- Name: ai_service_alembic_version ai_service_alembic_version_pkc; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_service_alembic_version
    ADD CONSTRAINT ai_service_alembic_version_pkc PRIMARY KEY (version_num);


--
-- Name: auth_tokens auth_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_tokens
    ADD CONSTRAINT auth_tokens_pkey PRIMARY KEY (id);


--
-- Name: auth_tokens auth_tokens_token_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auth_tokens
    ADD CONSTRAINT auth_tokens_token_key UNIQUE (token);


--
-- Name: coi_dirty_scopes coi_dirty_scopes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coi_dirty_scopes
    ADD CONSTRAINT coi_dirty_scopes_pkey PRIMARY KEY (conference_id, scope_type, scope_key);


--
-- Name: coi_refresh_state coi_refresh_state_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coi_refresh_state
    ADD CONSTRAINT coi_refresh_state_pkey PRIMARY KEY (conference_id);


--
-- Name: coi_relationships coi_relationships_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coi_relationships
    ADD CONSTRAINT coi_relationships_pkey PRIMARY KEY (id);


--
-- Name: conference_bookmarks conference_bookmarks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_bookmarks
    ADD CONSTRAINT conference_bookmarks_pkey PRIMARY KEY (id);


--
-- Name: conference_config_templates conference_config_templates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_config_templates
    ADD CONSTRAINT conference_config_templates_pkey PRIMARY KEY (template_id);


--
-- Name: conference_reviewers conference_reviewers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_reviewers
    ADD CONSTRAINT conference_reviewers_pkey PRIMARY KEY (id);


--
-- Name: conference_submissions conference_submissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_submissions
    ADD CONSTRAINT conference_submissions_pkey PRIMARY KEY (submission_id);


--
-- Name: conference_user_roles conference_user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_user_roles
    ADD CONSTRAINT conference_user_roles_pkey PRIMARY KEY (id);


--
-- Name: conferences conferences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conferences
    ADD CONSTRAINT conferences_pkey PRIMARY KEY (conference_id);


--
-- Name: discussion_messages discussion_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_messages
    ADD CONSTRAINT discussion_messages_pkey PRIMARY KEY (id);


--
-- Name: discussion_threads discussion_threads_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_threads
    ADD CONSTRAINT discussion_threads_pkey PRIMARY KEY (id);


--
-- Name: external_invitations external_invitations_conference_id_scholar_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_invitations
    ADD CONSTRAINT external_invitations_conference_id_scholar_id_key UNIQUE (conference_id, scholar_id);


--
-- Name: external_invitations external_invitations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_invitations
    ADD CONSTRAINT external_invitations_pkey PRIMARY KEY (id);


--
-- Name: notification_preferences notification_preferences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_preferences
    ADD CONSTRAINT notification_preferences_pkey PRIMARY KEY (id);


--
-- Name: notification_preferences notification_preferences_user_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notification_preferences
    ADD CONSTRAINT notification_preferences_user_email_key UNIQUE (user_email);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: paper_assignments paper_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_assignments
    ADD CONSTRAINT paper_assignments_pkey PRIMARY KEY (id);


--
-- Name: rebuttal_points rebuttal_points_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rebuttal_points
    ADD CONSTRAINT rebuttal_points_pkey PRIMARY KEY (id);


--
-- Name: rebuttal_points rebuttal_points_submission_id_point_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.rebuttal_points
    ADD CONSTRAINT rebuttal_points_submission_id_point_id_key UNIQUE (submission_id, point_id);


--
-- Name: review_audit_events review_audit_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_audit_events
    ADD CONSTRAINT review_audit_events_pkey PRIMARY KEY (id);


--
-- Name: schema_migrations schema_migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.schema_migrations
    ADD CONSTRAINT schema_migrations_pkey PRIMARY KEY (version);


--
-- Name: scholar_papers scholar_papers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_papers
    ADD CONSTRAINT scholar_papers_pkey PRIMARY KEY (id);


--
-- Name: scholar_papers scholar_papers_semantic_scholar_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_papers
    ADD CONSTRAINT scholar_papers_semantic_scholar_id_key UNIQUE (semantic_scholar_id);


--
-- Name: scholar_profile_papers scholar_profile_papers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profile_papers
    ADD CONSTRAINT scholar_profile_papers_pkey PRIMARY KEY (profile_id, paper_id);


--
-- Name: scholar_profiles scholar_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profiles
    ADD CONSTRAINT scholar_profiles_pkey PRIMARY KEY (id);


--
-- Name: scholar_profiles scholar_profiles_semantic_scholar_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profiles
    ADD CONSTRAINT scholar_profiles_semantic_scholar_id_key UNIQUE (semantic_scholar_id);


--
-- Name: scholar_profiles scholar_profiles_user_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profiles
    ADD CONSTRAINT scholar_profiles_user_id_unique UNIQUE (user_id);


--
-- Name: semantic_scholar_cache semantic_scholar_cache_cache_key_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.semantic_scholar_cache
    ADD CONSTRAINT semantic_scholar_cache_cache_key_key UNIQUE (cache_key);


--
-- Name: semantic_scholar_cache semantic_scholar_cache_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.semantic_scholar_cache
    ADD CONSTRAINT semantic_scholar_cache_pkey PRIMARY KEY (id);


--
-- Name: conferences unique_conferences_acronym; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conferences
    ADD CONSTRAINT unique_conferences_acronym UNIQUE (acronym);


--
-- Name: usage_events usage_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usage_events
    ADD CONSTRAINT usage_events_pkey PRIMARY KEY (id);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- Name: idx_ai_messages_thread_created; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_ai_messages_thread_created ON ai.ai_messages USING btree (thread_id, created_at);


--
-- Name: idx_ai_sessions_last_activity; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_ai_sessions_last_activity ON ai.ai_sessions USING btree (last_activity_at);


--
-- Name: idx_ai_sessions_status; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_ai_sessions_status ON ai.ai_sessions USING btree (status);


--
-- Name: idx_ai_sessions_user_last_activity_thread; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_ai_sessions_user_last_activity_thread ON ai.ai_sessions USING btree (user_id, last_activity_at, thread_id);


--
-- Name: idx_ai_tool_audit_thread; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_ai_tool_audit_thread ON ai.ai_tool_audit USING btree (thread_id, requested_at);


--
-- Name: idx_ai_tool_audit_tool_name; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_ai_tool_audit_tool_name ON ai.ai_tool_audit USING btree (tool_name);


--
-- Name: idx_ai_tool_audit_user; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_ai_tool_audit_user ON ai.ai_tool_audit USING btree (user_id, requested_at);


--
-- Name: idx_gating_runs_conference_created_at; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_gating_runs_conference_created_at ON ai.gating_runs USING btree (conference_id, created_at);


--
-- Name: idx_gating_runs_submission_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_gating_runs_submission_id ON ai.gating_runs USING btree (submission_id) WHERE (submission_id IS NOT NULL);


--
-- Name: idx_gating_stage_records_run_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_gating_stage_records_run_id ON ai.gating_stage_records USING btree (run_id);


--
-- Name: idx_paper_annotation_artifacts_scope_generated; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_paper_annotation_artifacts_scope_generated ON ai.paper_annotation_artifacts USING btree (conference_id, assignment_id, submission_id, actor_id, generated_at);


--
-- Name: idx_paper_annotation_runs_scope_created; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_paper_annotation_runs_scope_created ON ai.paper_annotation_runs USING btree (conference_id, assignment_id, created_at);


--
-- Name: idx_paper_annotation_stage_records_run_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_paper_annotation_stage_records_run_id ON ai.paper_annotation_stage_records USING btree (run_id);


--
-- Name: idx_review_quality_audit_runs_scope_created; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_review_quality_audit_runs_scope_created ON ai.review_quality_audit_runs USING btree (conference_id, assignment_id, created_at);


--
-- Name: idx_reviewer_briefing_artifacts_scope_generated; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_reviewer_briefing_artifacts_scope_generated ON ai.reviewer_briefing_artifacts USING btree (conference_id, assignment_id, submission_id, actor_id, generated_at);


--
-- Name: idx_reviewer_briefing_runs_scope_created; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_reviewer_briefing_runs_scope_created ON ai.reviewer_briefing_runs USING btree (conference_id, assignment_id, created_at);


--
-- Name: idx_reviewer_briefing_stage_records_run_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_reviewer_briefing_stage_records_run_id ON ai.reviewer_briefing_stage_records USING btree (run_id);


--
-- Name: idx_reviewer_initial_analysis_artifacts_scope_generated; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_reviewer_initial_analysis_artifacts_scope_generated ON ai.reviewer_initial_analysis_artifacts USING btree (conference_id, assignment_id, submission_id, actor_id, generated_at);


--
-- Name: idx_reviewer_initial_analysis_runs_scope_created; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_reviewer_initial_analysis_runs_scope_created ON ai.reviewer_initial_analysis_runs USING btree (conference_id, assignment_id, created_at);


--
-- Name: idx_reviewer_initial_analysis_stage_records_run_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX idx_reviewer_initial_analysis_stage_records_run_id ON ai.reviewer_initial_analysis_stage_records USING btree (run_id);


--
-- Name: ix_ai_ai_messages_message_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX ix_ai_ai_messages_message_id ON ai.ai_messages USING btree (message_id);


--
-- Name: ix_ai_ai_messages_thread_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX ix_ai_ai_messages_thread_id ON ai.ai_messages USING btree (thread_id);


--
-- Name: ix_ai_ai_sessions_user_id; Type: INDEX; Schema: ai; Owner: -
--

CREATE INDEX ix_ai_ai_sessions_user_id ON ai.ai_sessions USING btree (user_id);


--
-- Name: idx_auth_tokens_email_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_auth_tokens_email_type ON public.auth_tokens USING btree (user_email, token_type);


--
-- Name: idx_auth_tokens_token; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_auth_tokens_token ON public.auth_tokens USING btree (token);


--
-- Name: idx_coi_conference_author; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_coi_conference_author ON public.coi_relationships USING btree (conference_id, author_email);


--
-- Name: idx_coi_conference_reviewer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_coi_conference_reviewer ON public.coi_relationships USING btree (conference_id, reviewer_id);


--
-- Name: idx_coi_dirty_scopes_conference_updated; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_coi_dirty_scopes_conference_updated ON public.coi_dirty_scopes USING btree (conference_id, updated_at);


--
-- Name: idx_coi_severity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_coi_severity ON public.coi_relationships USING btree (severity);


--
-- Name: idx_coi_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_coi_type ON public.coi_relationships USING btree (relationship_type);


--
-- Name: idx_conference_bookmarks_conference_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_bookmarks_conference_id ON public.conference_bookmarks USING btree (conference_id);


--
-- Name: idx_conference_bookmarks_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_conference_bookmarks_unique ON public.conference_bookmarks USING btree (user_email, conference_id);


--
-- Name: idx_conference_bookmarks_user_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_bookmarks_user_email ON public.conference_bookmarks USING btree (user_email);


--
-- Name: idx_conference_config_templates_owner_updated_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_config_templates_owner_updated_at ON public.conference_config_templates USING btree (owner_email, updated_at DESC);


--
-- Name: idx_conference_reviewers_conference_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_reviewers_conference_id ON public.conference_reviewers USING btree (conference_id);


--
-- Name: idx_conference_reviewers_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_reviewers_status ON public.conference_reviewers USING btree (status);


--
-- Name: idx_conference_reviewers_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_reviewers_user_id ON public.conference_reviewers USING btree (user_id);


--
-- Name: idx_conference_submissions_author; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_submissions_author ON public.conference_submissions USING btree (author);


--
-- Name: idx_conference_submissions_conference_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_submissions_conference_id ON public.conference_submissions USING btree (conference_id);


--
-- Name: idx_conference_submissions_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_submissions_status ON public.conference_submissions USING btree (status);


--
-- Name: idx_conference_user_roles_conference_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_user_roles_conference_id ON public.conference_user_roles USING btree (conference_id);


--
-- Name: idx_conference_user_roles_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_user_roles_role ON public.conference_user_roles USING btree (role);


--
-- Name: idx_conference_user_roles_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_user_roles_status ON public.conference_user_roles USING btree (status);


--
-- Name: idx_conference_user_roles_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_conference_user_roles_unique ON public.conference_user_roles USING btree (conference_id, user_email);


--
-- Name: idx_conference_user_roles_user_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_user_roles_user_email ON public.conference_user_roles USING btree (user_email);


--
-- Name: idx_conference_user_roles_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conference_user_roles_user_id ON public.conference_user_roles USING btree (user_id);


--
-- Name: idx_conferences_acronym; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conferences_acronym ON public.conferences USING btree (acronym);


--
-- Name: idx_conferences_area_chair; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conferences_area_chair ON public.conferences USING btree (area_chair);


--
-- Name: idx_conferences_chair; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conferences_chair ON public.conferences USING btree (chair);


--
-- Name: idx_conferences_co_chairs; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conferences_co_chairs ON public.conferences USING gin (co_chairs);


--
-- Name: idx_conferences_primary_contact; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conferences_primary_contact ON public.conferences USING btree (primary_contact);


--
-- Name: idx_conferences_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_conferences_status ON public.conferences USING btree (status);


--
-- Name: idx_discussion_messages_author; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_discussion_messages_author ON public.discussion_messages USING btree (author_id);


--
-- Name: idx_discussion_messages_thread; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_discussion_messages_thread ON public.discussion_messages USING btree (thread_id);


--
-- Name: idx_discussion_threads_conference; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_discussion_threads_conference ON public.discussion_threads USING btree (conference_id);


--
-- Name: idx_discussion_threads_reviewer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_discussion_threads_reviewer ON public.discussion_threads USING btree (reviewer_id);


--
-- Name: idx_discussion_threads_submission; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_discussion_threads_submission ON public.discussion_threads USING btree (submission_id);


--
-- Name: idx_external_invitations_conference_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_external_invitations_conference_id ON public.external_invitations USING btree (conference_id);


--
-- Name: idx_external_invitations_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_external_invitations_status ON public.external_invitations USING btree (status);


--
-- Name: idx_external_invitations_token; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_external_invitations_token ON public.external_invitations USING btree (invitation_token) WHERE (invitation_token IS NOT NULL);


--
-- Name: idx_notification_preferences_user_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notification_preferences_user_email ON public.notification_preferences USING btree (user_email);


--
-- Name: idx_notifications_conference_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_conference_id ON public.notifications USING btree (conference_id);


--
-- Name: idx_notifications_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_type ON public.notifications USING btree (type);


--
-- Name: idx_notifications_user_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user_email ON public.notifications USING btree (user_email);


--
-- Name: idx_notifications_user_email_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user_email_created_at ON public.notifications USING btree (user_email, created_at DESC);


--
-- Name: idx_notifications_user_email_read; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_notifications_user_email_read ON public.notifications USING btree (user_email, read);


--
-- Name: idx_paper_assignments_conference; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_paper_assignments_conference ON public.paper_assignments USING btree (conference_id);


--
-- Name: idx_paper_assignments_review_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_paper_assignments_review_status ON public.paper_assignments USING btree (review_status);


--
-- Name: idx_paper_assignments_reviewer; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_paper_assignments_reviewer ON public.paper_assignments USING btree (reviewer_id);


--
-- Name: idx_paper_assignments_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_paper_assignments_status ON public.paper_assignments USING btree (status);


--
-- Name: idx_paper_assignments_submission; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_paper_assignments_submission ON public.paper_assignments USING btree (submission_id);


--
-- Name: idx_paper_assignments_suggested; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_paper_assignments_suggested ON public.paper_assignments USING btree (conference_id, status) WHERE ((status)::text = 'suggested'::text);


--
-- Name: idx_paper_assignments_unique; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX idx_paper_assignments_unique ON public.paper_assignments USING btree (submission_id, reviewer_id);


--
-- Name: idx_review_audit_events_assignment_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_review_audit_events_assignment_created_at ON public.review_audit_events USING btree (assignment_id, created_at DESC);


--
-- Name: idx_review_audit_events_conference_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_review_audit_events_conference_created_at ON public.review_audit_events USING btree (conference_id, created_at DESC);


--
-- Name: idx_ss_cache_key; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ss_cache_key ON public.semantic_scholar_cache USING btree (cache_key);


--
-- Name: idx_ss_cache_type; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_ss_cache_type ON public.semantic_scholar_cache USING btree (cache_type);


--
-- Name: idx_submissions_track; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_submissions_track ON public.conference_submissions USING btree (track);


--
-- Name: idx_usage_events_event_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_usage_events_event_created_at ON public.usage_events USING btree (event_name, created_at DESC);


--
-- Name: idx_usage_events_role_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_usage_events_role_created_at ON public.usage_events USING btree (role, created_at DESC);


--
-- Name: idx_usage_events_session_created_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_usage_events_session_created_at ON public.usage_events USING btree (session_id, created_at);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_email_trgm; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_email_trgm ON public.users USING gin (email public.gin_trgm_ops);


--
-- Name: ai_messages ai_messages_thread_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_messages
    ADD CONSTRAINT ai_messages_thread_id_fkey FOREIGN KEY (thread_id) REFERENCES ai.ai_sessions(thread_id) ON DELETE CASCADE;


--
-- Name: ai_tool_audit ai_tool_audit_thread_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.ai_tool_audit
    ADD CONSTRAINT ai_tool_audit_thread_id_fkey FOREIGN KEY (thread_id) REFERENCES ai.ai_sessions(thread_id) ON DELETE CASCADE;


--
-- Name: gating_stage_records gating_stage_records_run_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.gating_stage_records
    ADD CONSTRAINT gating_stage_records_run_id_fkey FOREIGN KEY (run_id) REFERENCES ai.gating_runs(id) ON DELETE CASCADE;


--
-- Name: paper_annotation_artifacts paper_annotation_artifacts_run_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.paper_annotation_artifacts
    ADD CONSTRAINT paper_annotation_artifacts_run_id_fkey FOREIGN KEY (run_id) REFERENCES ai.paper_annotation_runs(id) ON DELETE CASCADE;


--
-- Name: paper_annotation_stage_records paper_annotation_stage_records_run_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.paper_annotation_stage_records
    ADD CONSTRAINT paper_annotation_stage_records_run_id_fkey FOREIGN KEY (run_id) REFERENCES ai.paper_annotation_runs(id) ON DELETE CASCADE;


--
-- Name: reviewer_briefing_artifacts reviewer_briefing_artifacts_run_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_briefing_artifacts
    ADD CONSTRAINT reviewer_briefing_artifacts_run_id_fkey FOREIGN KEY (run_id) REFERENCES ai.reviewer_briefing_runs(id) ON DELETE CASCADE;


--
-- Name: reviewer_briefing_stage_records reviewer_briefing_stage_records_run_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_briefing_stage_records
    ADD CONSTRAINT reviewer_briefing_stage_records_run_id_fkey FOREIGN KEY (run_id) REFERENCES ai.reviewer_briefing_runs(id) ON DELETE CASCADE;


--
-- Name: reviewer_initial_analysis_artifacts reviewer_initial_analysis_artifacts_run_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_initial_analysis_artifacts
    ADD CONSTRAINT reviewer_initial_analysis_artifacts_run_id_fkey FOREIGN KEY (run_id) REFERENCES ai.reviewer_initial_analysis_runs(id) ON DELETE CASCADE;


--
-- Name: reviewer_initial_analysis_stage_records reviewer_initial_analysis_stage_records_run_id_fkey; Type: FK CONSTRAINT; Schema: ai; Owner: -
--

ALTER TABLE ONLY ai.reviewer_initial_analysis_stage_records
    ADD CONSTRAINT reviewer_initial_analysis_stage_records_run_id_fkey FOREIGN KEY (run_id) REFERENCES ai.reviewer_initial_analysis_runs(id) ON DELETE CASCADE;


--
-- Name: coi_dirty_scopes coi_dirty_scopes_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coi_dirty_scopes
    ADD CONSTRAINT coi_dirty_scopes_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conferences(conference_id) ON DELETE CASCADE;


--
-- Name: coi_refresh_state coi_refresh_state_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.coi_refresh_state
    ADD CONSTRAINT coi_refresh_state_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conferences(conference_id) ON DELETE CASCADE;


--
-- Name: conference_config_templates conference_config_templates_owner_email_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.conference_config_templates
    ADD CONSTRAINT conference_config_templates_owner_email_fkey FOREIGN KEY (owner_email) REFERENCES public.users(email) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: discussion_messages discussion_messages_author_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_messages
    ADD CONSTRAINT discussion_messages_author_id_fkey FOREIGN KEY (author_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: discussion_messages discussion_messages_thread_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_messages
    ADD CONSTRAINT discussion_messages_thread_id_fkey FOREIGN KEY (thread_id) REFERENCES public.discussion_threads(id) ON DELETE CASCADE;


--
-- Name: discussion_threads discussion_threads_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_threads
    ADD CONSTRAINT discussion_threads_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conferences(conference_id) ON DELETE CASCADE;


--
-- Name: discussion_threads discussion_threads_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_threads
    ADD CONSTRAINT discussion_threads_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- Name: discussion_threads discussion_threads_submission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discussion_threads
    ADD CONSTRAINT discussion_threads_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES public.conference_submissions(submission_id) ON DELETE CASCADE;


--
-- Name: external_invitations external_invitations_accepted_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_invitations
    ADD CONSTRAINT external_invitations_accepted_user_id_fkey FOREIGN KEY (accepted_user_id) REFERENCES public.users(user_id) ON DELETE SET NULL;


--
-- Name: external_invitations external_invitations_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_invitations
    ADD CONSTRAINT external_invitations_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conferences(conference_id) ON DELETE CASCADE;


--
-- Name: external_invitations external_invitations_invited_by_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.external_invitations
    ADD CONSTRAINT external_invitations_invited_by_fkey FOREIGN KEY (invited_by) REFERENCES public.users(user_id);


--
-- Name: paper_assignments paper_assignments_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_assignments
    ADD CONSTRAINT paper_assignments_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conferences(conference_id) ON DELETE CASCADE;


--
-- Name: paper_assignments paper_assignments_reviewer_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_assignments
    ADD CONSTRAINT paper_assignments_reviewer_id_fkey FOREIGN KEY (reviewer_id) REFERENCES public.conference_reviewers(id) ON DELETE CASCADE;


--
-- Name: paper_assignments paper_assignments_submission_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.paper_assignments
    ADD CONSTRAINT paper_assignments_submission_id_fkey FOREIGN KEY (submission_id) REFERENCES public.conference_submissions(submission_id) ON DELETE CASCADE;


--
-- Name: review_audit_events review_audit_events_assignment_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_audit_events
    ADD CONSTRAINT review_audit_events_assignment_id_fkey FOREIGN KEY (assignment_id) REFERENCES public.paper_assignments(id) ON DELETE CASCADE;


--
-- Name: review_audit_events review_audit_events_conference_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.review_audit_events
    ADD CONSTRAINT review_audit_events_conference_id_fkey FOREIGN KEY (conference_id) REFERENCES public.conferences(conference_id) ON DELETE CASCADE;


--
-- Name: scholar_profile_papers scholar_profile_papers_paper_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profile_papers
    ADD CONSTRAINT scholar_profile_papers_paper_id_fkey FOREIGN KEY (paper_id) REFERENCES public.scholar_papers(id) ON DELETE CASCADE;


--
-- Name: scholar_profile_papers scholar_profile_papers_profile_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profile_papers
    ADD CONSTRAINT scholar_profile_papers_profile_id_fkey FOREIGN KEY (profile_id) REFERENCES public.scholar_profiles(id) ON DELETE CASCADE;


--
-- Name: scholar_profiles scholar_profiles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.scholar_profiles
    ADD CONSTRAINT scholar_profiles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(user_id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict ru80sDxzcSeeSJbv48O3rRam4OnFF5tWWfQIpNBr2ZSGiV9BUFobQA7L8b8v3pr

