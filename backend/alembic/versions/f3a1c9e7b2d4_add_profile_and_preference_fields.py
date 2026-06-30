"""add profile picture, google id, and notification/privacy preference fields

Revision ID: f3a1c9e7b2d4
Revises: d0b0bff2185a
Create Date: 2026-06-29 00:00:00.000000

"""
from alembic import op
import sqlalchemy as sa


# revision identifiers, used by Alembic.
revision = 'f3a1c9e7b2d4'
down_revision = 'd0b0bff2185a'
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column('users', sa.Column('profile_picture_path', sa.String(500), nullable=True))
    op.add_column('users', sa.Column('google_id', sa.String(255), nullable=True))
    op.create_unique_constraint('uq_users_google_id', 'users', ['google_id'])
    op.add_column('users', sa.Column('notifications_enabled', sa.Boolean(), nullable=False, server_default=sa.true()))
    op.add_column('users', sa.Column('email_notifications_enabled', sa.Boolean(), nullable=False, server_default=sa.true()))
    op.add_column('users', sa.Column('profile_visibility', sa.String(20), nullable=False, server_default='standard'))


def downgrade() -> None:
    op.drop_column('users', 'profile_visibility')
    op.drop_column('users', 'email_notifications_enabled')
    op.drop_column('users', 'notifications_enabled')
    op.drop_constraint('uq_users_google_id', 'users', type_='unique')
    op.drop_column('users', 'google_id')
    op.drop_column('users', 'profile_picture_path')
