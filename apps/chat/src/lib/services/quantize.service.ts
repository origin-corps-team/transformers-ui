/**
 * QuantizeService - Stateless quantization API layer
 *
 * Wraps the engine's quantize routes: GET /quantize/formats lists the live
 * format ladder (name, bpw, id) and POST /quantize re-quantizes a server-local
 * `.quant` file into a target format. Synchronous on the server: the POST
 * answers once the output file is written. No reactive state; consumed by the
 * quantize page.
 */

import { API_QUANTIZE } from '#lib/constants/index.ts';
import type { ApiQuantizeFormatsResponse, ApiQuantizeResponse } from '#lib/types/index.ts';
import { apiFetch, apiPost } from '#lib/utils/index.ts';

export class QuantizeService {
	/**
	 * The engine's live format ladder, in id order.
	 *
	 * @returns Every format the server can encode, with its claimed bits per weight
	 * @throws {ApiError} If the request fails (e.g. an older server without the route)
	 */
	static async formats(): Promise<ApiQuantizeFormatsResponse> {
		return apiFetch<ApiQuantizeFormatsResponse>(API_QUANTIZE.FORMATS);
	}

	/**
	 * Re-quantize a server-local `.quant` file into the target format.
	 * The request runs to completion: the server quantizes a worker thread and
	 * answers with the written file's path, size and block accounting.
	 *
	 * @param model - Path of the input `.quant` file on the server's machine
	 * @param format - Target format name (a `name` from {@link formats}), or a short alias like `q4`
	 * @param output - Optional output path; the server writes `<input>-<format>.quant` beside the input when omitted
	 * @returns The written file's path and accounting
	 * @throws {ApiError} 400 for bad input, 404 when the input file is missing, 500 when quantization fails
	 */
	static async quantize(
		model: string,
		format: string,
		output?: string
	): Promise<ApiQuantizeResponse> {
		const payload: { model: string; format: string; output?: string } = { model, format };

		if (output && output.trim() !== '') {
			payload.output = output.trim();
		}

		return apiPost<ApiQuantizeResponse>(API_QUANTIZE.QUANTIZE, payload);
	}
}
