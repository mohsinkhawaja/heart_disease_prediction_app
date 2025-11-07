"""add audit log table and record_type column

Revision ID: 20250829_01
Revises: 7561e4d2416d
Create Date: 2025-08-29
"""
from alembic import op
import sqlalchemy as sa

# revision identifiers, used by Alembic.
revision = '20250829_01'
down_revision = '7561e4d2416d'
branch_labels = None
depends_on = None

def upgrade() -> None:
    op.add_column('ecg_records', sa.Column('record_type', sa.String(length=30), nullable=True))
    op.create_table(
        'audit_logs',
        sa.Column('id', sa.Integer(), primary_key=True),
        sa.Column('user_id', sa.Integer(), nullable=True),
        sa.Column('action', sa.String(length=100), nullable=False),
        sa.Column('resource', sa.String(length=200), nullable=True),
        sa.Column('method', sa.String(length=10), nullable=True),
        sa.Column('status_code', sa.Integer(), nullable=True),
        sa.Column('ip_address', sa.String(length=50), nullable=True),
        sa.Column('user_agent', sa.String(length=255), nullable=True),
        sa.Column('details', sa.JSON(), nullable=True),
        sa.Column('timestamp', sa.DateTime(timezone=True), server_default=sa.text('CURRENT_TIMESTAMP')),
    )
    op.execute("UPDATE ecg_records SET record_type='image' WHERE record_type IS NULL")
    op.alter_column('ecg_records','record_type', existing_type=sa.String(length=30), nullable=False)

def downgrade() -> None:
    op.drop_table('audit_logs')
    op.drop_column('ecg_records','record_type')
