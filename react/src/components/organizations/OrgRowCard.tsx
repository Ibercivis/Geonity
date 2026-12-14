import { Link } from 'react-router-dom'
import { useState } from 'react'
import { Building2 } from '@/components/main/icons'
import { mediaUrl } from '@/lib/utils'
import { orgDescriptionText, orgName } from '@/api/orgExplore'
import type { OrgType } from '@/api/organizations'
import type { Organization } from '@/types'
import { orgTypeNames } from './org-meta'
export function OrgRowCard({ org, types }: { org: Organization; types: OrgType[] }) {
  const [failed, setFailed] = useState(false)
  const names = orgTypeNames(org, types),
    description = orgDescriptionText(org)
  return (
    <Link to={`/organizations/${org.id}`} className="main-org-card">
      <div className="main-org-card-top">
        <div className="main-org-logo">
          {org.logo && !failed ? (
            <img src={mediaUrl(org.logo)} alt="" loading="lazy" onError={() => setFailed(true)} />
          ) : (
            <Building2 aria-hidden />
          )}
        </div>
        <div className="main-org-card-copy">
          <h3 className="line-clamp-2">{orgName(org)}</h3>
          {description && <p className="line-clamp-2">{description}</p>}
        </div>
      </div>
      {!!names.length && (
        <div className="main-project-topics">
          {names.slice(0, 2).map((name) => (
            <span key={name} className="main-topic">
              {name}
            </span>
          ))}
          {names.length > 2 && (
            <span className="main-topic" title={names.slice(2).join(', ')}>
              +{names.length - 2}
            </span>
          )}
        </div>
      )}
    </Link>
  )
}
