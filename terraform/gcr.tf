# ---------------------------------------------
# Artifact Registry
# ---------------------------------------------
# Artifact Registryリポジトリの作成
resource "google_artifact_registry_repository" "nextjs_hono_portal_app_repo" {
  location      = var.gcp_region
  repository_id = var.repository_id
  description   = "Docker repository for Next.js Hono Portal App"
  format        = "DOCKER"

  # 古いイメージの削除はポリシーに任せる（デプロイのワークフローでは消さない）。
  # 1 デプロイで index・イメージ本体・provenance の 3 バージョンができ、親 index が残る子は個別に
  # 削除できないため、digest 単位で消すスクリプトは失敗する（issue #169）。ポリシーは参照中の子を消さない。
  cleanup_policy_dry_run = false

  # KEEP は DELETE より優先される。KEEP だけでは何も削除されないため、両方を定義する。
  cleanup_policies {
    id     = "delete-old-versions"
    action = "DELETE"
    condition {
      tag_state  = "ANY"
      older_than = "604800s" # 7 日。短期間に連続デプロイしても、直近のイメージを消さない
    }
  }

  cleanup_policies {
    id     = "keep-recent-versions"
    action = "KEEP"
    most_recent_versions {
      keep_count = 15 # 直近 5 デプロイ分（1 デプロイ = 3 バージョン）。ロールバック用に残す
    }
  }
}
