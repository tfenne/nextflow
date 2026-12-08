#!/usr/bin/env nextflow
/*
 * Copyright 2013-2026, Seqera Labs
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

/*
 * A task failing with errorStrategy 'finish' must let the running task complete,
 * even though a join with failOnMismatch is still waiting for the failed task's output
 */
process slow {
  errorStrategy 'finish'
  input:  val x
  output: tuple val(x), stdout

  script:
  if( x != 'fail' )
  """
    sleep 5
    echo done_$x
  """
  else
  """
    exit 99
  """
}

process quick {
  input:  val x
  output: tuple val(x), val('quick')

  script:
  'true'
}

workflow {
  ids = channel.of('a', 'fail')
  quick(ids)
    .join(slow(ids), failOnMismatch: true)
    .view()
}
